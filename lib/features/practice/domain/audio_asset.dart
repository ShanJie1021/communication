import 'dart:typed_data';

/// 音频来源：现场录音或上传文件。
enum AudioSourceType {
  recorded,
  uploaded;

  String get wire => name;

  String get label => switch (this) {
    AudioSourceType.recorded => '录音',
    AudioSourceType.uploaded => '上传',
  };

  static AudioSourceType parse(Object? raw) {
    final value = (raw ?? '').toString().trim().toLowerCase();
    if (value == 'uploaded' || value == 'upload' || value == 'file') {
      return AudioSourceType.uploaded;
    }
    return AudioSourceType.recorded;
  }
}

/// 单次采集到的音频：原始字节 + MIME/扩展名 + 时长。
class AudioAsset {
  const AudioAsset({
    required this.bytes,
    required this.mimeType,
    required this.ext,
    required this.durationMs,
    required this.sourceType,
  });

  final Uint8List bytes;
  final String mimeType;
  final String ext;
  final int durationMs;
  final AudioSourceType sourceType;

  int get sizeBytes => bytes.length;
}

/// 练习音频的统一限制。
const int kMaxAudioBytes = 25 * 1024 * 1024;
const int kMaxAudioDurationMs = 15 * 60 * 1000;

/// 录音 / 上传过程中的可展示异常。
class AudioCaptureException implements Exception {
  const AudioCaptureException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 把毫秒格式化为 m:ss（用于计时与时长展示）。
String formatDurationMs(int ms) {
  if (ms <= 0) return '0:00';
  final total = (ms / 1000).round();
  final m = total ~/ 60;
  final s = total % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / 1024 / 1024).toStringAsFixed(2)} MB';
}
