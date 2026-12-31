import 'dart:convert';

import 'package:communication/core/database/app_database.dart';
import 'package:communication/features/settings/data/settings_repository.dart';
import 'package:communication/features/settings/domain/ai_config.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/in_memory_secret_store.dart';

const _directConfig = AiConfig(
  channel: AnalysisChannel.direct,
  baseUrl: 'https://gateway.example.com/v1',
  apiKey: 'sk-secret-main',
  model: 'gpt-4o-mini',
  asrBaseUrl: 'https://asr.example.com/v1',
  asrApiKey: 'sk-secret-asr',
);

void main() {
  late AppDatabase db;
  late InMemorySecretStore secrets;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    secrets = InMemorySecretStore();
    repo = SettingsRepository(db, secretStore: secrets);
  });

  tearDown(() async {
    await db.close();
  });

  test('未保存过配置时返回默认两段式配置（地址 / 模型 / 密钥为空），不读不写安全存储', () async {
    final config = await repo.loadAiConfig();
    expect(config.channel, AnalysisChannel.twoStage);
    expect(config.baseUrl, isEmpty);
    expect(config.model, isEmpty);
    expect(config.apiKey, isEmpty);
    expect(secrets.values, isEmpty);
  });

  test('保存配置时密钥只进安全存储，SQLite 中始终为空字符串', () async {
    await repo.saveAiConfig(_directConfig);

    final raw = await db.getSetting(SettingsRepository.aiConfigKey);
    expect(raw, isNotNull);
    expect(raw, isNot(contains('sk-secret-main')));
    expect(raw, isNot(contains('sk-secret-asr')));
    final dbJson = jsonDecode(raw!) as Map<String, dynamic>;
    expect(dbJson['apiKey'], '');
    expect(dbJson['asrApiKey'], '');
    expect(dbJson['baseUrl'], 'https://gateway.example.com/v1');
    expect(dbJson['model'], 'gpt-4o-mini');

    expect(
      secrets.values.values,
      containsAll(['sk-secret-main', 'sk-secret-asr']),
    );

    final loaded = await repo.loadAiConfig();
    expect(loaded.apiKey, 'sk-secret-main');
    expect(loaded.asrApiKey, 'sk-secret-asr');
    expect(loaded.baseUrl, 'https://gateway.example.com/v1');
    expect(loaded.asrBaseUrl, 'https://asr.example.com/v1');
  });

  test('watchAiConfig 每次推送都合并安全存储里的密钥', () async {
    await repo.saveAiConfig(_directConfig);
    final emitted = await repo.watchAiConfig().first;
    expect(emitted.apiKey, 'sk-secret-main');
    expect(emitted.asrApiKey, 'sk-secret-asr');

    await repo.saveAiConfig(_directConfig.copyWith(model: 'gpt-4.1-mini'));
    final next = await repo.watchAiConfig().first;
    expect(next.model, 'gpt-4.1-mini');
    expect(next.apiKey, 'sk-secret-main');
  });

  test('旧版本留在 SQLite 的明文密钥首次读取时迁移到安全存储并被抹掉', () async {
    // 模拟旧版本直接写入数据库的配置（带明文 apiKey / asrApiKey）。
    final legacy = _directConfig.copyWith(
      channel: AnalysisChannel.twoStage,
      asrModel: 'whisper-1',
    );
    await db.setSetting('ai_config', jsonEncode(legacy.toJson()));
    expect(await db.getSetting('ai_config'), contains('sk-secret-main'));

    final loaded = await repo.loadAiConfig();
    expect(loaded.apiKey, 'sk-secret-main');
    expect(loaded.asrApiKey, 'sk-secret-asr');
    expect(loaded.channel, AnalysisChannel.twoStage);

    final after = await db.getSetting('ai_config');
    expect(after, isNot(contains('sk-secret-main')));
    expect(after, isNot(contains('sk-secret-asr')));
    expect(
      secrets.values.values,
      containsAll(['sk-secret-main', 'sk-secret-asr']),
    );

    // 再次读取仍能拿到密钥（来自安全存储）。
    expect((await repo.loadAiConfig()).apiKey, 'sk-secret-main');
  });

  test('保存空密钥会删除安全存储中的项；恢复默认后数据库与密钥同时清空', () async {
    await repo.saveAiConfig(_directConfig);
    expect(secrets.values, isNotEmpty);

    await repo.saveAiConfig(_directConfig.copyWith(apiKey: '', asrApiKey: ''));
    expect(secrets.values, isEmpty);
    expect((await repo.loadAiConfig()).apiKey, isEmpty);

    await repo.saveAiConfig(_directConfig);
    await repo.resetAiConfig();
    expect(await db.getSetting('ai_config'), isNull);
    expect(secrets.values, isEmpty);
    final loaded = await repo.loadAiConfig();
    expect(loaded.channel, AnalysisChannel.twoStage);
    expect(loaded.baseUrl, isEmpty);
    expect(loaded.model, isEmpty);
    expect(loaded.apiKey, isEmpty);
  });

  test('安全存储读取失败时退回 SQLite 中的旧值，且不会丢数据', () async {
    await db.setSetting('ai_config', jsonEncode(_directConfig.toJson()));
    secrets.failOnRead = true;
    secrets.failOnWrite = true;

    final loaded = await repo.loadAiConfig();
    expect(loaded.apiKey, 'sk-secret-main');
    expect(loaded.asrApiKey, 'sk-secret-asr');
    // 迁移写入失败时不能清掉旧数据，否则密钥就丢了。
    expect(await db.getSetting('ai_config'), contains('sk-secret-main'));
  });

  test('安全存储不可用且数据库已去密钥时，读取仍返回配置本身', () async {
    await repo.saveAiConfig(_directConfig);
    secrets.failOnRead = true;

    final loaded = await repo.loadAiConfig();
    expect(loaded.baseUrl, 'https://gateway.example.com/v1');
    expect(loaded.model, 'gpt-4o-mini');
    expect(loaded.apiKey, isEmpty);
  });
}
