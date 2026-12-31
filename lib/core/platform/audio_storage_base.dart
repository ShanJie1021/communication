import 'dart:typed_data';

/// 音频存储适配器（仅存原始字节）。
///
/// 音频保存在应用私有文档目录下，[ref] 为相对路径（形如 `audio/<uuid>.<ext>`）。
abstract class AudioStorage {
  /// 生成一个唯一的音频引用（形如 `audio/<uuid>.<ext>`）。
  String buildRef({required String id, required String ext});

  /// 保存音频字节，返回实际生效的 [ref]。
  Future<String> save({
    required String ref,
    required Uint8List bytes,
    required String mimeType,
  });

  /// 读取音频字节；不存在时返回 null。
  Future<Uint8List?> read(String ref);

  Future<bool> exists(String ref);

  Future<void> delete(String ref);

  /// 尽力清理该存储层的全部音频。
  Future<void> clearAll();
}
