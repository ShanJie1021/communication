import 'dart:convert';
import 'dart:typed_data';

import 'package:communication/features/analysis/data/asr/pcm_wav.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _wav({
  required int sampleRate,
  required int channels,
  required int bits,
  bool float = false,
  required List<int> data,
}) {
  final out = BytesBuilder();
  void ascii(String s) => out.add(s.codeUnits);
  void u16(int v) => out.add([v & 0xff, (v >> 8) & 0xff]);
  void u32(int v) =>
      out.add([v & 0xff, (v >> 8) & 0xff, (v >> 16) & 0xff, (v >> 24) & 0xff]);
  final blockAlign = channels * (bits ~/ 8);
  ascii('RIFF');
  u32(36 + data.length);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(float ? 3 : 1);
  u16(channels);
  u32(sampleRate);
  u32(sampleRate * blockAlign);
  u16(blockAlign);
  u16(bits);
  ascii('data');
  u32(data.length);
  out.add(data);
  return out.toBytes();
}

List<int> _pcm16(List<int> values) {
  final bytes = <int>[];
  for (final v in values) {
    bytes.add(v & 0xff);
    bytes.add((v >> 8) & 0xff);
  }
  return bytes;
}

void main() {
  group('tryDecodeWav', () {
    test('16 位立体声混为单声道', () {
      final bytes = _wav(
        sampleRate: 16000,
        channels: 2,
        bits: 16,
        data: _pcm16([16384, -16384, 32767, 32767, -32768, -32768]),
      );
      final pcm = tryDecodeWav(bytes);
      expect(pcm, isNotNull);
      expect(pcm!.length, 3);
      expect(pcm[0], closeTo(0.0, 0.001));
      expect(pcm[1], closeTo(1.0, 0.001));
      expect(pcm[2], closeTo(-1.0, 0.001));
    });

    test('8 kHz 单声道会线性重采样到 16 kHz', () {
      final bytes = _wav(
        sampleRate: 8000,
        channels: 1,
        bits: 16,
        data: _pcm16([16384, -16384]),
      );
      final pcm = tryDecodeWav(bytes);
      expect(pcm, isNotNull);
      expect(pcm!.length, 4);
      expect(pcm[0], closeTo(0.5, 0.001));
      expect(pcm[2], closeTo(-0.5, 0.001));
    });

    test('24 位 PCM 正确做符号扩展', () {
      final bytes = _wav(
        sampleRate: 16000,
        channels: 1,
        bits: 24,
        data: [0x00, 0x00, 0x40, 0x00, 0x00, 0x80],
      );
      final pcm = tryDecodeWav(bytes);
      expect(pcm, isNotNull);
      expect(pcm!.length, 2);
      expect(pcm[0], closeTo(0.5, 0.001));
      expect(pcm[1], closeTo(-1.0, 0.001));
    });

    test('32 位浮点 WAV 直接读取归一化采样', () {
      final raw = ByteData(8);
      raw.setFloat32(0, 0.25, Endian.little);
      raw.setFloat32(4, -0.75, Endian.little);
      final bytes = _wav(
        sampleRate: 16000,
        channels: 1,
        bits: 32,
        float: true,
        data: raw.buffer.asUint8List(),
      );
      final pcm = tryDecodeWav(bytes);
      expect(pcm, isNotNull);
      expect(pcm!.length, 2);
      expect(pcm[0], closeTo(0.25, 0.0001));
      expect(pcm[1], closeTo(-0.75, 0.0001));
    });

    test('非 WAV 数据返回 null，避免误判', () {
      expect(tryDecodeWav(Uint8List.fromList([1, 2, 3, 4])), isNull);
      expect(
        tryDecodeWav(Uint8List.fromList(utf8.encode('not a wav file'))),
        isNull,
      );
    });
  });

  group('resampleTo16k', () {
    test('16 kHz 原样返回，其它采样率按比例输出', () {
      final same = Float32List.fromList([0.1, 0.2, 0.3]);
      expect(identical(resampleTo16k(same, 16000), same), isTrue);
      final up = resampleTo16k(same, 8000);
      expect(up.length, 6);
      expect(resampleTo16k(Float32List(0), 44100), isEmpty);
    });
  });
}
