import 'dart:async';

import 'package:record/record.dart';

import '../../../core/platform/recorder_platform.dart';
import '../data/audio_store.dart';
import '../domain/audio_asset.dart';

/// 录音采集服务：封装 record 插件，统一启动、暂停续录与结果读取。
class AudioCaptureService {
  AudioCaptureService({RecorderPlatform? platform})
    : _platform = platform ?? createRecorderPlatform();

  final RecorderPlatform _platform;
  final AudioRecorder _recorder = AudioRecorder();
  final Stopwatch _watch = Stopwatch();

  RecorderLaunchConfig? _launch;
  bool _paused = false;

  /// 是否有一段正在录制（或暂停中）的录音。
  bool get isRecording => _launch != null;
  bool get isPaused => _paused;

  /// 当前已录制时长（不含暂停阶段）。
  int get elapsedMs => _watch.elapsedMilliseconds;

  Future<bool> hasPermission() async {
    try {
      return await _recorder.hasPermission();
    } catch (_) {
      return false;
    }
  }

  Future<void> start() async {
    if (_launch != null) return;
    try {
      final launch = await _platform.prepare(_recorder);
      await _recorder.start(launch.recordConfig, path: launch.path);
      _launch = launch;
      _paused = false;
      _watch
        ..reset()
        ..start();
    } catch (e) {
      _launch = null;
      throw AudioCaptureException(_friendlyStartError(e));
    }
  }

  String _friendlyStartError(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('permission') ||
        text.contains('notallowed') ||
        text.contains('denied')) {
      return '没有麦克风权限。请在系统设置中允许“沟通复盘”使用麦克风后重试。';
    }
    if (text.contains('notfound') ||
        text.contains('no device') ||
        text.contains('device')) {
      return '没有检测到可用的麦克风设备，请检查设备连接后重试。';
    }
    if (text.contains('notsupported') || text.contains('unsupported')) {
      return '当前设备不支持所需的录音编码，请改用“上传音频”模式。';
    }
    return '录音启动失败：$error';
  }

  Future<void> pause() async {
    if (_launch == null || _paused) return;
    await _recorder.pause();
    _paused = true;
    _watch.stop();
  }

  Future<void> resume() async {
    if (_launch == null || !_paused) return;
    await _recorder.resume();
    _paused = false;
    _watch.start();
  }

  /// 结束录音并读取音频字节；没有有效录音时返回 null。
  Future<AudioAsset?> stop() async {
    final launch = _launch;
    if (launch == null) return null;
    _launch = null;
    _paused = false;
    final elapsed = _watch.elapsedMilliseconds;
    _watch
      ..stop()
      ..reset();
    String? path;
    try {
      path = await _recorder.stop();
    } catch (e) {
      throw AudioCaptureException('结束录音失败：$e');
    }
    if (path == null || path.isEmpty) return null;
    final data = await _platform.collect(path, launch.ext);
    if (data.bytes.isEmpty) {
      throw const AudioCaptureException('没有录到任何声音，请检查麦克风后重试。');
    }
    final probed = await probeAudioDurationMs(data.bytes, data.mimeType);
    return AudioAsset(
      bytes: data.bytes,
      mimeType: data.mimeType,
      ext: data.ext,
      durationMs: probed > 0 ? probed : elapsed,
      sourceType: AudioSourceType.recorded,
    );
  }

  /// 放弃本次录音。
  Future<void> cancel() async {
    if (_launch == null) return;
    _launch = null;
    _paused = false;
    _watch
      ..stop()
      ..reset();
    try {
      await _recorder.cancel();
    } catch (_) {}
  }

  /// 录音振幅流（dBFS，通常在 -60..0 之间）。
  Stream<Amplitude> amplitudeStream({
    Duration interval = const Duration(milliseconds: 120),
  }) {
    return _recorder.onAmplitudeChanged(interval);
  }

  Future<void> dispose() async {
    try {
      await _recorder.dispose();
    } catch (_) {}
  }
}
