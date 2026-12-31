import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../../core/platform/recorder_platform_base.dart';
import '../domain/audio_asset.dart';
import 'audio_store.dart';

/// 支持上传的音频扩展名。
const List<String> kUploadAudioExtensions = [
  'mp3',
  'm4a',
  'wav',
  'aac',
  'ogg',
  'webm',
];

class PickedAudioFile {
  const PickedAudioFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// 调起系统文件选择器选择一段音频；用户取消时返回 null。
Future<PickedAudioFile?> pickAudioFile() async {
  final file = await FilePicker.pickFile(
    dialogTitle: '选择要分析的音频',
    type: FileType.custom,
    allowedExtensions: kUploadAudioExtensions,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedAudioFile(name: file.name, bytes: bytes);
}

/// 校验并组装上传音频：限制 25MB / 15 分钟，并探测真实时长。
Future<AudioAsset> buildUploadedAudio(PickedAudioFile file) async {
  if (file.bytes.isEmpty) {
    throw const AudioCaptureException('所选文件是空的，请重新选择。');
  }
  if (file.bytes.length > kMaxAudioBytes) {
    throw AudioCaptureException(
      '音频文件过大（${formatBytes(file.bytes.length)}），请上传不超过 25MB 的文件。',
    );
  }
  final dot = file.name.lastIndexOf('.');
  final ext = dot >= 0 && dot < file.name.length - 1
      ? file.name.substring(dot + 1).toLowerCase()
      : 'mp3';
  final mime = mimeForExt(ext);
  final durationMs = await probeAudioDurationMs(file.bytes, mime);
  if (durationMs > kMaxAudioDurationMs) {
    throw AudioCaptureException(
      '音频时长过长（${formatDurationMs(durationMs)}），请控制在 15 分钟以内。',
    );
  }
  if (durationMs <= 0) {
    throw const AudioCaptureException(
      '无法解析该音频文件，请确认它是有效的 mp3 / m4a / wav / aac / ogg / webm 音频。',
    );
  }
  return AudioAsset(
    bytes: file.bytes,
    mimeType: mime,
    ext: ext,
    durationMs: durationMs,
    sourceType: AudioSourceType.uploaded,
  );
}
