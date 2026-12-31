import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'audio_storage_base.dart';

/// 原生端音频存储：应用私有文档目录 `<docs>/communication_audio/<uuid>.<ext>`。
class IoAudioStorage implements AudioStorage {
  static const String _folder = 'communication_audio';

  Future<Directory> _baseDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, _folder));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  String buildRef({required String id, required String ext}) {
    final safeExt = ext.trim().isEmpty ? 'bin' : ext.trim().toLowerCase();
    return 'audio/$id.$safeExt';
  }

  @override
  Future<String> save({
    required String ref,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final dir = await _baseDir();
    final file = File(p.join(dir.path, p.basename(ref)));
    await file.writeAsBytes(bytes, flush: true);
    return ref;
  }

  @override
  Future<Uint8List?> read(String ref) async {
    if (ref.trim().isEmpty) return null;
    final dir = await _baseDir();
    final file = File(p.join(dir.path, p.basename(ref)));
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<bool> exists(String ref) async {
    if (ref.trim().isEmpty) return false;
    final dir = await _baseDir();
    return File(p.join(dir.path, p.basename(ref))).exists();
  }

  @override
  Future<void> delete(String ref) async {
    if (ref.trim().isEmpty) return;
    final dir = await _baseDir();
    final file = File(p.join(dir.path, p.basename(ref)));
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> clearAll() async {
    final dir = await _baseDir();
    if (await dir.exists()) {
      await for (final entity in dir.list()) {
        try {
          await entity.delete(recursive: true);
        } catch (_) {}
      }
    }
  }
}
