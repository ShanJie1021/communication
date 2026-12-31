import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 敏感信息（AI 接口的 API Key 等）存储抽象。
///
/// 这些值不写进 SQLite，而是交给平台安全存储（Android Keystore / iOS Keychain），
/// 避免设备备份、root / 越狱或导出数据库时泄露。
abstract class SecretStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

/// 基于 flutter_secure_storage 的默认实现。
///
/// Android 使用 Keystore 包装的 AES-GCM 加密存储（API 23+，工程 minSdk 为 24）；
/// iOS 使用 Keychain。密钥不以明文落盘，卸载 App 后随之失效。
class SecureSecretStore implements SecretStore {
  const SecureSecretStore();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
