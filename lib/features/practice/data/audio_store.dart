import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../core/platform/audio_storage.dart';
import '../../../core/platform/bytes_audio_player.dart';
import '../domain/audio_asset.dart';

/// 音频持久化入口：把内存中的音频字节交给跨端 [AudioStorage]。
class AudioStore {
  AudioStore(this._storage);

  final AudioStorage _storage;
  static const Uuid _uuid = Uuid();

  /// 保存音频并返回可用于数据库存储的 audio_ref。
  Future<String> save(AudioAsset asset) {
    final id = _uuid.v4();
    final ref = _storage.buildRef(id: id, ext: asset.ext);
    return _storage.save(
      ref: ref,
      bytes: asset.bytes,
      mimeType: asset.mimeType,
    );
  }

  Future<Uint8List?> readBytes(String ref) => _storage.read(ref);

  Future<bool> exists(String ref) => _storage.exists(ref);

  Future<void> delete(String ref) => _storage.delete(ref);
}

/// 通过 just_audio 探测音频真实时长（毫秒）；无法解码时返回 0。
Future<int> probeAudioDurationMs(Uint8List bytes, String mimeType) async {
  if (bytes.isEmpty) return 0;
  final player = BytesAudioPlayer();
  try {
    final duration = await player
        .setBytes(bytes, mimeType: mimeType)
        .timeout(const Duration(seconds: 20));
    final ms = duration?.inMilliseconds ?? 0;
    return ms > 0 ? ms : 0;
  } catch (_) {
    return 0;
  } finally {
    try {
      await player.dispose();
    } catch (_) {}
  }
}
