import 'package:communication/core/platform/secret_store.dart';

/// 测试用的内存密钥存储，模拟平台安全存储（Android Keystore / iOS Keychain）。
class InMemorySecretStore implements SecretStore {
  InMemorySecretStore({this.failOnRead = false, this.failOnWrite = false});

  final Map<String, String> values = {};
  bool failOnRead;
  bool failOnWrite;

  @override
  Future<String?> read(String key) async {
    if (failOnRead) throw StateError('secure storage unavailable');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (failOnWrite) throw StateError('secure storage unavailable');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}
