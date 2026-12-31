import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../domain/ai_config.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const String aiConfigKey = 'ai_config';

  Stream<AiConfig> watchAiConfig() {
    return _db.watchSetting(aiConfigKey).map(AiConfig.fromJsonString);
  }

  Future<AiConfig> loadAiConfig() async {
    return AiConfig.fromJsonString(await _db.getSetting(aiConfigKey));
  }

  Future<void> saveAiConfig(AiConfig config) {
    return _db.setSetting(aiConfigKey, jsonEncode(config.toJson()));
  }

  Future<void> resetAiConfig() {
    return _db.deleteSetting(aiConfigKey);
  }
}
