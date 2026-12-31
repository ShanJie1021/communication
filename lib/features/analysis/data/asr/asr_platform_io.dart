import 'dart:io';
import 'dart:typed_data';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'asr_platform_base.dart';
import 'pcm_wav.dart';

/// 把内置模型文件复制到应用支持目录 `<support>/asr_models/voxnexus/<folder>`
/// （按文件长度判断是否需要重写）。
Future<String> writeModelFile(
  String folder,
  String name,
  Uint8List bytes,
) async {
  try {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'asr_models', 'voxnexus', folder));
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, name));
    if (!await file.exists() || await file.length() != bytes.length) {
      await file.writeAsBytes(bytes, flush: true);
    }
    return file.path;
  } catch (e) {
    throw LocalAsrException('内置模型写入应用目录失败：$e');
  }
}

/// WAV 直接解析；其它格式（m4a / mp3 / aac / ogg / webm 等）交给 FFmpeg 解码。
Future<Float32List> decodeAudioToPcm16k(
  Uint8List bytes, {
  required String mime,
  required String ext,
}) async {
  final wav = tryDecodeWav(bytes);
  if (wav != null) return wav;

  Directory? tmp;
  File? input;
  File? output;
  try {
    tmp = await getTemporaryDirectory();
    await tmp.create(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final safeExt = ext.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = safeExt.isEmpty ? '' : '.$safeExt';
    final inPath = p.join(tmp.path, 'asr_in_$stamp$suffix');
    final outPath = p.join(tmp.path, 'asr_out_$stamp.pcm');
    input = File(inPath);
    await input.writeAsBytes(bytes, flush: true);
    final command =
        '-hide_banner -loglevel error -nostdin -i "$inPath" '
        '-vn -ar 16000 -ac 1 -f f32le -acodec pcm_f32le -y "$outPath"';
    final session = await FFmpegKit.execute(command);
    final code = await session.getReturnCode();
    output = File(outPath);
    if (!ReturnCode.isSuccess(code) || !await output.exists()) {
      final logs = (await session.getOutput()) ?? '';
      final lastLine =
          logs
              .trim()
              .split(RegExp(r'\r?\n'))
              .where((l) => l.trim().isNotEmpty)
              .lastOrNull ??
          '';
      final detail = lastLine.isEmpty ? 'FFmpeg 无法解码这段音频' : lastLine;
      throw LocalAsrException('音频解码失败：$detail');
    }
    final raw = await output.readAsBytes();
    if (raw.length < 4) throw const LocalAsrException('音频为空或无法解码');
    final count = raw.length ~/ 4;
    final samples = Float32List(count);
    final bd = ByteData.sublistView(raw);
    for (var i = 0; i < count; i++) {
      samples[i] = bd.getFloat32(i * 4, Endian.little);
    }
    return samples;
  } catch (e) {
    if (e is LocalAsrException) rethrow;
    throw LocalAsrException('音频解码失败：$e');
  } finally {
    for (final f in [input, output]) {
      try {
        if (f != null && await f.exists()) await f.delete();
      } catch (_) {}
    }
  }
}
