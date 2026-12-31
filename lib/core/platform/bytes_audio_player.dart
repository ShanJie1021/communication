// StreamAudioSource 在 just_audio 中标记为 experimental，这里显式接受该风险。
// ignore_for_file: experimental_member_use

import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';

/// 内存字节音频播放器：把数据库/存储中的音频字节交给 just_audio 播放，
/// 不依赖可被回收的临时路径或 Blob URL。
///
/// - 原生：基于 [StreamAudioSource]，由 just_audio 的本地代理提供字节流；
/// - Web：just_audio 0.10.x 会把 [StreamAudioSource] 转为 data URL 播放。
class BytesAudioPlayer {
  BytesAudioPlayer() : player = AudioPlayer();

  final AudioPlayer player;

  /// 载入新的音频字节并返回探测到的时长（失败时抛出 PlayerException 等）。
  Future<Duration?> setBytes(
    Uint8List bytes, {
    required String mimeType,
  }) async {
    await player.stop();
    final source = _BytesStreamAudioSource(
      bytes,
      mimeType.trim().isEmpty ? 'audio/mpeg' : mimeType.trim(),
    );
    return player.setAudioSource(source);
  }

  Future<void> stop() => player.stop();

  Future<void> dispose() => player.dispose();
}

class _BytesStreamAudioSource extends StreamAudioSource {
  _BytesStreamAudioSource(this._bytes, this._contentType) : super(tag: 'bytes');

  final Uint8List _bytes;
  final String _contentType;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final total = _bytes.length;
    final from = (start ?? 0).clamp(0, total);
    final to = (end ?? total).clamp(from, total);
    final slice = Uint8List.sublistView(_bytes, from, to);
    return StreamAudioResponse(
      sourceLength: total,
      contentLength: slice.length,
      offset: from,
      contentType: _contentType,
      stream: Stream<List<int>>.value(slice),
    );
  }
}
