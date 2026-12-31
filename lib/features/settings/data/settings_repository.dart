import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/platform/secret_store.dart';
import '../domain/ai_config.dart';

/// AI 配置仓库。
///
/// 通道 / 地址 / 模型名 / 温度等非敏感字段以 JSON 存在 SQLite 的 `app_settings.ai_config`；
/// `apiKey` 与 `asrApiKey` 单独写入平台安全存储（[SecretStore]），SQLite 中始终为空字符串。
/// 旧版本把密钥明文写在 SQLite 里，首次读取时会自动迁移到安全存储并把库里的明文抹掉。
class SettingsRepository {
  SettingsRepository(this._db, {SecretStore? secretStore})
    : _secrets = secretStore ?? const SecureSecretStore();

  final AppDatabase _db;
  final SecretStore _secrets;

  static const String aiConfigKey = 'ai_config';
  static const String _apiKeySecret = 'ai_config.apiKey';
  static const String _asrApiKeySecret = 'ai_config.asrApiKey';

  Stream<AiConfig> watchAiConfig() {
    return _db.watchSetting(aiConfigKey).asyncMap((raw) {
      return _hydrate(AiConfig.fromJsonString(raw));
    });
  }

  Future<AiConfig> loadAiConfig() async {
    final stored = AiConfig.fromJsonString(await _db.getSetting(aiConfigKey));
    return _hydrate(stored);
  }

  /// 保存配置：先把密钥写入安全存储，再把去掉密钥的配置写入 SQLite。
  /// 密钥为空时删除安全存储中对应的项。
  Future<void> saveAiConfig(AiConfig config) async {
    await _writeSecret(_apiKeySecret, config.apiKey);
    await _writeSecret(_asrApiKeySecret, config.asrApiKey);
    await _writeDbConfig(config);
  }

  Future<void> resetAiConfig() async {
    await _db.deleteSetting(aiConfigKey);
    await clearSecrets();
  }

  /// 清空安全存储里的全部 AI 密钥（「清空全部数据」时调用；尽力而为，不抛出）。
  Future<void> clearSecrets() async {
    await _deleteSecret(_apiKeySecret);
    await _deleteSecret(_asrApiKeySecret);
  }

  /// 用安全存储里的密钥补全配置；发现旧版本留在 SQLite 的明文密钥时顺带迁移。
  Future<AiConfig> _hydrate(AiConfig stored) async {
    try {
      final secretApiKey = await _secrets.read(_apiKeySecret) ?? '';
      final secretAsrKey = await _secrets.read(_asrApiKeySecret) ?? '';
      final hasLegacyKeys =
          stored.apiKey.isNotEmpty || stored.asrApiKey.isNotEmpty;
      if (!hasLegacyKeys) {
        return stored.copyWith(apiKey: secretApiKey, asrApiKey: secretAsrKey);
      }
      final apiKey = secretApiKey.isNotEmpty ? secretApiKey : stored.apiKey;
      final asrApiKey = secretAsrKey.isNotEmpty
          ? secretAsrKey
          : stored.asrApiKey;
      await _writeSecret(_apiKeySecret, apiKey);
      await _writeSecret(_asrApiKeySecret, asrApiKey);
      // 重写 SQLite 中的配置，抹掉遗留的明文密钥。
      await _writeDbConfig(stored);
      return stored.copyWith(apiKey: apiKey, asrApiKey: asrApiKey);
    } catch (_) {
      // 安全存储暂不可用（如钥匙串被锁）：退回 SQLite 中已有的值，不阻塞读取。
      return stored;
    }
  }

  Future<void> _writeDbConfig(AiConfig config) {
    final sanitized = config.copyWith(apiKey: '', asrApiKey: '');
    return _db.setSetting(aiConfigKey, jsonEncode(sanitized.toJson()));
  }

  Future<void> _writeSecret(String key, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await _deleteSecret(key);
    } else {
      await _secrets.write(key, trimmed);
    }
  }

  Future<void> _deleteSecret(String key) async {
    try {
      await _secrets.delete(key);
    } catch (_) {
      // 删除失败（例如安全存储不可用）不阻塞主流程。
    }
  }
}
