import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'asr_platform.dart';
import 'local_model.dart';

/// App 内置的 VoxNexus 语音转写引擎。
///
/// - offline/、offline-int8/：OfflineRecognizer 整段离线识别（优先 offline/，
///   其次 offline-int8/）。
/// - int8/：OnlineRecognizer 流式识别（整段送入后补静音再取结果）。
///
/// 模型只在首次使用时加载；识别器按模型缓存；所有加载与识别调用串行执行。
class VoxNexusLocalAsr {
  VoxNexusLocalAsr({AssetBundle? bundle, this.probeLoader})
    : _bundle = bundle ?? rootBundle;

  static final VoxNexusLocalAsr instance = VoxNexusLocalAsr();

  static const int _sampleRate = 16000;
  static const int _tailSilenceSamples = 10560; // 0.66 秒静音，帮助流式模型吐出末尾 token。

  final AssetBundle _bundle;

  /// 可选的探测函数，测试或嵌入场景可注入；默认扫描 AssetManifest。
  final LocalModelProbeLoader? probeLoader;

  Future<LocalModelProbe>? _probeFuture;
  Future<void>? _bindingFuture;
  bool _bindingsReady = false;
  Future<void> _tail = Future<void>.value();
  final Map<String, _LoadedRecognizer> _loaded = {};

  /// 探测当前包内是否有可用模型。结果在实例生命周期内缓存。
  Future<LocalModelProbe> probe() {
    final existing = _probeFuture;
    if (existing != null) return existing;
    final future = (probeLoader ?? probeLocalModel)();
    _probeFuture = future;
    // 探测失败（例如 AssetManifest 读取异常）不缓存，下次调用可重试。
    future.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_probeFuture, future)) _probeFuture = null;
      },
    );
    return future;
  }

  Future<bool> isAvailable() async => (await probe()).isAvailable;

  /// 把一段音频转写为文字；失败时抛出 [LocalAsrException]。
  ///
  /// [mime] 与 [ext] 为音频格式提示，用于原生端选择解码方式。
  Future<String> transcribe(
    Uint8List bytes, {
    String mime = '',
    String ext = '',
  }) {
    return _serialized(() async {
      final result = await probe();
      final info = result.info;
      if (info == null) {
        throw LocalAsrException(result.unavailableReason);
      }
      if (bytes.isEmpty) {
        throw const LocalAsrException('音频为空，无法转写。');
      }

      final samples = await decodeAudioToPcm16k(bytes, mime: mime, ext: ext);
      if (samples.isEmpty) {
        throw const LocalAsrException('音频为空或无法解码。');
      }

      final recognizer = await _recognizerFor(info);
      final String text;
      try {
        text = recognizer.run(samples);
      } catch (e) {
        throw LocalAsrException('内置语音识别推理失败：$e');
      }
      final trimmed = text.trim();
      if (trimmed.isEmpty) {
        throw const LocalAsrException('没有识别到语音内容：音频可能没有人声或过短，请重新录制后再试。');
      }
      return trimmed;
    });
  }

  Future<T> _serialized<T>(Future<T> Function() action) async {
    final previous = _tail;
    final gate = Completer<void>();
    _tail = gate.future;
    await previous;
    try {
      return await action();
    } finally {
      gate.complete();
    }
  }

  Future<void> _ensureBindings() async {
    if (_bindingsReady) return;
    try {
      await (_bindingFuture ??= sherpa.initBindingsAsync());
      _bindingsReady = true;
    } catch (e) {
      _bindingFuture = null;
      if (e is LocalAsrException) rethrow;
      throw LocalAsrException('内置语音识别运行时初始化失败：$e');
    }
  }

  Future<_LoadedRecognizer> _recognizerFor(LocalModelInfo info) async {
    final cached = _loaded[info.folder];
    if (cached != null) return cached;

    await _ensureBindings();

    final paths = <String, String>{};
    try {
      for (final name in kLocalModelFileNames) {
        final data = await _bundle.load(info.assetPath(name));
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        paths[name] = await writeModelFile(info.folder, name, bytes);
      }
    } on LocalAsrException {
      rethrow;
    } catch (e) {
      throw LocalAsrException('读取内置模型文件失败：$e');
    }

    try {
      final loaded = info.isStreaming
          ? _LoadedRecognizer.streaming(_createOnlineRecognizer(paths))
          : _LoadedRecognizer.offline(_createOfflineRecognizer(paths));
      _loaded[info.folder] = loaded;
      return loaded;
    } on LocalAsrException {
      rethrow;
    } catch (e) {
      throw LocalAsrException('加载内置模型失败，模型文件可能不完整或与当前平台不匹配：$e');
    }
  }

  String _require(Map<String, String> paths, String name) {
    final value = paths[name];
    if (value == null || value.isEmpty) {
      throw LocalAsrException('内置模型缺少 $name 文件');
    }
    return value;
  }

  sherpa.OfflineRecognizer _createOfflineRecognizer(Map<String, String> paths) {
    final config = sherpa.OfflineRecognizerConfig(
      feat: const sherpa.FeatureConfig(sampleRate: _sampleRate, featureDim: 80),
      model: sherpa.OfflineModelConfig(
        transducer: sherpa.OfflineTransducerModelConfig(
          encoder: _require(paths, 'encoder.onnx'),
          decoder: _require(paths, 'decoder.onnx'),
          joiner: _require(paths, 'joiner.onnx'),
        ),
        tokens: _require(paths, 'tokens.txt'),
        numThreads: 2,
        provider: 'cpu',
        debug: false,
        modelType: '',
      ),
      decodingMethod: 'modified_beam_search',
      maxActivePaths: 4,
      blankPenalty: 0.6,
    );
    return sherpa.OfflineRecognizer(config);
  }

  sherpa.OnlineRecognizer _createOnlineRecognizer(Map<String, String> paths) {
    final config = sherpa.OnlineRecognizerConfig(
      feat: const sherpa.FeatureConfig(sampleRate: _sampleRate, featureDim: 80),
      model: sherpa.OnlineModelConfig(
        transducer: sherpa.OnlineTransducerModelConfig(
          encoder: _require(paths, 'encoder.onnx'),
          decoder: _require(paths, 'decoder.onnx'),
          joiner: _require(paths, 'joiner.onnx'),
        ),
        tokens: _require(paths, 'tokens.txt'),
        numThreads: 2,
        provider: 'cpu',
        debug: false,
        modelType: '',
      ),
      decodingMethod: 'greedy_search',
      enableEndpoint: false,
    );
    return sherpa.OnlineRecognizer(config);
  }
}

/// 一次性探测/加载函数的类型，便于测试时注入。
typedef LocalModelProbeLoader = Future<LocalModelProbe> Function();

class _LoadedRecognizer {
  _LoadedRecognizer.offline(sherpa.OfflineRecognizer recognizer)
    : _offline = recognizer,
      _online = null;

  _LoadedRecognizer.streaming(sherpa.OnlineRecognizer recognizer)
    : _offline = null,
      _online = recognizer;

  final sherpa.OfflineRecognizer? _offline;
  final sherpa.OnlineRecognizer? _online;

  String run(Float32List samples) {
    final offline = _offline;
    if (offline != null) {
      final stream = offline.createStream();
      try {
        stream.acceptWaveform(samples: samples, sampleRate: 16000);
        offline.decode(stream);
        return offline.getResult(stream).text;
      } finally {
        stream.free();
      }
    }

    final online = _online!;
    final stream = online.createStream();
    try {
      stream.acceptWaveform(samples: samples, sampleRate: 16000);
      stream.acceptWaveform(
        samples: Float32List(VoxNexusLocalAsr._tailSilenceSamples),
        sampleRate: 16000,
      );
      stream.inputFinished();
      while (online.isReady(stream)) {
        online.decode(stream);
      }
      return online.getResult(stream).text;
    } finally {
      stream.free();
    }
  }
}
