import 'dart:typed_data';

import 'package:communication/features/analysis/data/asr/asr_platform.dart';
import 'package:communication/features/analysis/data/asr/local_model.dart';
import 'package:communication/features/analysis/data/asr/voxnexus_local_asr.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _completeAssets(String folder) => kLocalModelFileNames
    .map((name) => '$kLocalModelAssetRoot/$folder/$name')
    .toSet();

void main() {
  group('内置模型探测（resolveLocalModelProbe）', () {
    test('没有任何模型文件时不可用，提示中包含三个目录', () {
      final probe = resolveLocalModelProbe({});
      expect(probe.isAvailable, isFalse);
      expect(probe.info, isNull);
      expect(probe.unavailableReason, contains('未找到内置模型'));
      expect(probe.unavailableReason, contains('offline/'));
      expect(probe.unavailableReason, contains('offline-int8/'));
      expect(probe.unavailableReason, contains('int8/'));
    });

    test('四个文件不齐全时不算可用', () {
      final assets = _completeAssets(kOfflineInt8ModelFolder)
        ..remove('$kLocalModelAssetRoot/$kOfflineInt8ModelFolder/joiner.onnx');
      final probe = resolveLocalModelProbe(assets);
      expect(probe.isAvailable, isFalse);
      expect(probe.hasOfflineInt8, isFalse);
    });

    test('只有 int8/ 时回落到流式导出', () {
      final probe = resolveLocalModelProbe(
        _completeAssets(kStreamingModelFolder),
      );
      expect(probe.info, LocalModelInfo.streaming);
      expect(probe.info?.folder, 'int8');
      expect(probe.info?.isStreaming, isTrue);
      expect(probe.info?.label, contains('流式'));
      expect(probe.hasInt8, isTrue);
      expect(probe.hasOffline, isFalse);
      expect(probe.hasOfflineInt8, isFalse);
    });

    test('只有 offline-int8/ 时优先于 int8/，仍走整段离线识别', () {
      final assets = {
        ..._completeAssets(kOfflineInt8ModelFolder),
        ..._completeAssets(kStreamingModelFolder),
      };
      final probe = resolveLocalModelProbe(assets);
      expect(probe.info, LocalModelInfo.offlineInt8);
      expect(probe.info?.folder, 'offline-int8');
      expect(probe.info?.isStreaming, isFalse);
      expect(probe.info?.label, 'offline-int8 整段离线导出');
      expect(
        probe.info?.assetPath('encoder.onnx'),
        'assets/asr/voxnexus/offline-int8/encoder.onnx',
      );
      expect(probe.hasOffline, isFalse);
      expect(probe.hasOfflineInt8, isTrue);
      expect(probe.hasInt8, isTrue);
    });

    test('offline/ 与 offline-int8/ 同时完整时优先 offline/', () {
      final assets = {
        ..._completeAssets(kOfflineModelFolder),
        ..._completeAssets(kOfflineInt8ModelFolder),
      };
      final probe = resolveLocalModelProbe(assets);
      expect(probe.info, LocalModelInfo.offline);
      expect(probe.info?.folder, 'offline');
      expect(probe.hasOffline, isTrue);
      expect(probe.hasOfflineInt8, isTrue);
      expect(probe.hasInt8, isFalse);
    });
  });

  group('VoxNexusLocalAsr', () {
    test('没有可用模型时 probe 不可用，转写给出包含处理办法的中文提示', () async {
      final asr = VoxNexusLocalAsr(
        probeLoader: () async => const LocalModelProbe(),
      );
      expect(await asr.isAvailable(), isFalse);
      await expectLater(
        asr.transcribe(
          Uint8List.fromList([1, 2, 3, 4]),
          mime: 'audio/wav',
          ext: 'wav',
        ),
        throwsA(
          isA<LocalAsrException>().having(
            (e) => e.message,
            'message',
            contains('未找到内置模型'),
          ),
        ),
      );
    });

    test('只找到 int8/ 但四个文件不齐时仍不可用', () {
      const probe = LocalModelProbe(hasInt8: true);
      expect(probe.isAvailable, isFalse);
      expect(probe.unavailableReason, contains('未找到内置模型'));
      expect(probe.unavailableReason, contains('offline/'));
      expect(probe.unavailableReason, contains('int8/'));
    });

    test('探测到完整 offline/ 时可用，空音频在进入推理前被拦截', () async {
      final asr = VoxNexusLocalAsr(
        probeLoader: () async => const LocalModelProbe(
          info: LocalModelInfo.offline,
          hasOffline: true,
        ),
      );
      expect(await asr.isAvailable(), isTrue);
      final probe = await asr.probe();
      expect(probe.info?.folder, 'offline');
      expect(probe.info?.isStreaming, isFalse);
      expect(
        probe.info?.assetPath('tokens.txt'),
        'assets/asr/voxnexus/offline/tokens.txt',
      );

      await expectLater(
        asr.transcribe(Uint8List(0), mime: 'audio/wav', ext: 'wav'),
        throwsA(
          isA<LocalAsrException>().having(
            (e) => e.message,
            'message',
            contains('音频为空'),
          ),
        ),
      );
    });

    test('探测到完整 offline-int8/ 时可用且不走流式路径', () async {
      final asr = VoxNexusLocalAsr(
        probeLoader: () async => const LocalModelProbe(
          info: LocalModelInfo.offlineInt8,
          hasOfflineInt8: true,
        ),
      );
      final probe = await asr.probe();
      expect(await asr.isAvailable(), isTrue);
      expect(probe.info?.folder, 'offline-int8');
      expect(probe.info?.isStreaming, isFalse);

      await expectLater(
        asr.transcribe(Uint8List(0), mime: 'audio/wav', ext: 'wav'),
        throwsA(
          isA<LocalAsrException>().having(
            (e) => e.message,
            'message',
            contains('音频为空'),
          ),
        ),
      );
    });

    test('只有 int8/ 时回落到流式导出', () async {
      final asr = VoxNexusLocalAsr(
        probeLoader: () async => const LocalModelProbe(
          info: LocalModelInfo.streaming,
          hasInt8: true,
        ),
      );
      final probe = await asr.probe();
      expect(probe.info?.folder, 'int8');
      expect(probe.info?.label, contains('流式'));
    });
  });
}
