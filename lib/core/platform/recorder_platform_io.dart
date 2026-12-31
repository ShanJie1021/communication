import 'dart:io';

import 'package:record/record.dart';

import 'recorder_platform_base.dart';

/// 原生端：AAC-LC / 24kHz / 单声道 / 64kbps，输出到系统临时目录的 m4a 文件。
class IoRecorderPlatform implements RecorderPlatform {
  @override
  Future<RecorderLaunchConfig> prepare(AudioRecorder recorder) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final path =
        '${Directory.systemTemp.path}${Platform.pathSeparator}comm_rec_$stamp.m4a';
    return RecorderLaunchConfig(
      recordConfig: const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 24000,
        numChannels: 1,
        bitRate: 64000,
      ),
      path: path,
      ext: 'm4a',
    );
  }

  @override
  Future<CapturedAudioData> collect(String path, String ext) async {
    final file = File(path);
    final bytes = await file.readAsBytes();
    try {
      await file.delete();
    } catch (_) {
      // 临时文件清理失败不影响本次录音结果。
    }
    return CapturedAudioData(bytes: bytes, mimeType: mimeForExt(ext), ext: ext);
  }
}

RecorderPlatform createRecorderPlatform() => IoRecorderPlatform();
