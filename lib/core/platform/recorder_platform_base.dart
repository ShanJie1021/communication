import 'dart:typed_data';

import 'package:record/record.dart';

/// 一次录音的启动参数（编码格式与输出位置）。
class RecorderLaunchConfig {
  const RecorderLaunchConfig({
    required this.recordConfig,
    required this.path,
    required this.ext,
  });

  final RecordConfig recordConfig;

  /// 传给 [AudioRecorder.start] 的 path：系统临时目录下的文件路径。
  final String path;

  /// 音频扩展名（不含点），当前实现为 m4a。
  final String ext;
}

/// 采集完成后的音频数据。
class CapturedAudioData {
  const CapturedAudioData({
    required this.bytes,
    required this.mimeType,
    required this.ext,
  });

  final Uint8List bytes;
  final String mimeType;
  final String ext;
}

/// 录音平台适配：准备编码参数与输出路径，并在结束后读取音频字节、清理临时文件。
abstract class RecorderPlatform {
  /// 准备编码参数与输出路径。
  Future<RecorderLaunchConfig> prepare(AudioRecorder recorder);

  /// 读取 [AudioRecorder.stop] 返回的路径，得到音频字节并清理临时资源。
  Future<CapturedAudioData> collect(String path, String ext);
}

String mimeForExt(String ext) {
  switch (ext.toLowerCase().replaceFirst('.', '')) {
    case 'm4a':
    case 'mp4':
      return 'audio/mp4';
    case 'mp3':
      return 'audio/mpeg';
    case 'wav':
      return 'audio/wav';
    case 'aac':
      return 'audio/aac';
    case 'ogg':
    case 'opus':
      return 'audio/ogg';
    case 'webm':
      return 'audio/webm';
    case 'flac':
      return 'audio/flac';
    default:
      return 'application/octet-stream';
  }
}

/// 根据 MIME 推断扩展名；识别失败时返回 [fallback]。
String extForMime(String mime, String fallback) {
  final m = mime.toLowerCase();
  if (m.contains('webm')) return 'webm';
  if (m.contains('ogg') || m.contains('opus')) return 'ogg';
  if (m.contains('wav')) return 'wav';
  if (m.contains('mpeg') || m.contains('mp3')) return 'mp3';
  if (m.contains('mp4') || m.contains('m4a')) return 'm4a';
  if (m.contains('aac')) return 'aac';
  if (m.contains('flac')) return 'flac';
  return fallback;
}
