import 'dart:typed_data';

/// 把任意采样率的单声道 PCM 线性重采样到 16 kHz。
Float32List resampleTo16k(Float32List samples, int srcRate) {
  if (srcRate == 16000 || samples.isEmpty) return samples;
  final ratio = 16000 / srcRate;
  final outLen = (samples.length * ratio).round();
  if (outLen <= 0) return Float32List(0);
  final out = Float32List(outLen);
  for (var i = 0; i < outLen; i++) {
    final srcPos = i / ratio;
    final idx = srcPos.floor();
    final frac = srcPos - idx;
    if (idx + 1 < samples.length) {
      out[i] = samples[idx] * (1 - frac) + samples[idx + 1] * frac;
    } else if (idx < samples.length) {
      out[i] = samples[idx];
    }
  }
  return out;
}

bool _tag(Uint8List b, int off, String s) {
  if (off + s.length > b.length) return false;
  for (var i = 0; i < s.length; i++) {
    if (b[off + i] != s.codeUnitAt(i)) return false;
  }
  return true;
}

/// 纯 Dart 解析 WAV（PCM 8/16/24/32 位或 32/64 位浮点），混为单声道并重采样到 16 kHz。
/// 不是 WAV 时返回 null。
Float32List? tryDecodeWav(Uint8List bytes) {
  if (bytes.length < 44 || !_tag(bytes, 0, 'RIFF') || !_tag(bytes, 8, 'WAVE')) {
    return null;
  }
  final bd = ByteData.sublistView(bytes);
  int? format;
  int? channels;
  int? sampleRate;
  int? bits;
  int? dataOff;
  int? dataLen;

  var pos = 12;
  while (pos + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(pos, pos + 4));
    final size = bd.getUint32(pos + 4, Endian.little);
    final body = pos + 8;
    if (id == 'fmt ') {
      if (size < 16 || body + 16 > bytes.length) return null;
      format = bd.getUint16(body, Endian.little);
      channels = bd.getUint16(body + 2, Endian.little);
      sampleRate = bd.getUint32(body + 4, Endian.little);
      bits = bd.getUint16(body + 14, Endian.little);
      // WAVE_FORMAT_EXTENSIBLE：真实格式在 SubFormat GUID 的前两个字节。
      if (format == 0xFFFE && size >= 40 && body + 26 <= bytes.length) {
        format = bd.getUint16(body + 24, Endian.little);
      }
    } else if (id == 'data') {
      dataOff = body;
      dataLen = size;
      break;
    }
    final next = body + size + (size.isOdd ? 1 : 0);
    if (next <= pos) break;
    pos = next;
  }

  if (format == null ||
      channels == null ||
      channels <= 0 ||
      sampleRate == null ||
      sampleRate <= 0 ||
      bits == null ||
      dataOff == null ||
      dataLen == null) {
    return null;
  }
  final isFloat = format == 3;
  final isPcm = format == 1;
  if (!isFloat && !isPcm) return null;
  if (isFloat && bits != 32 && bits != 64) return null;
  if (isPcm && bits != 8 && bits != 16 && bits != 24 && bits != 32) return null;

  final bytesPerSample = bits ~/ 8;
  final frameBytes = bytesPerSample * channels;
  if (frameBytes <= 0 || dataOff + frameBytes > bytes.length) return null;
  final available = bytes.length - dataOff;
  final len = dataLen > available ? available : dataLen;
  final frames = len ~/ frameBytes;
  if (frames <= 0) return Float32List(0);

  final mono = Float32List(frames);
  for (var f = 0; f < frames; f++) {
    final frame = dataOff + f * frameBytes;
    var sum = 0.0;
    for (var c = 0; c < channels; c++) {
      final p = frame + c * bytesPerSample;
      double v;
      if (isFloat) {
        v = bits == 32
            ? bd.getFloat32(p, Endian.little)
            : bd.getFloat64(p, Endian.little);
      } else if (bits == 8) {
        v = (bytes[p] - 128) / 128.0;
      } else if (bits == 16) {
        v = bd.getInt16(p, Endian.little) / 32768.0;
      } else if (bits == 24) {
        var x = bytes[p] | (bytes[p + 1] << 8) | (bytes[p + 2] << 16);
        if (x & 0x800000 != 0) x |= ~0xFFFFFF;
        v = x / 8388608.0;
      } else {
        v = bd.getInt32(p, Endian.little) / 2147483648.0;
      }
      sum += v;
    }
    mono[f] = sum / channels;
  }
  return resampleTo16k(mono, sampleRate);
}
