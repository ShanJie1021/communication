import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../practice/application/practice_providers.dart';
import '../../practice/data/audio_store.dart';
import '../../scenarios/application/scenario_providers.dart';
import '../../scenarios/data/scenario_repository.dart';
import '../data/settings_repository.dart';
import 'settings_providers.dart';

/// 本地数据清理：音频与会话/结果的联动删除。
class MaintenanceService {
  MaintenanceService(
    this._db,
    this._audioStore,
    this._scenarioRepo, [
    this._settingsRepository,
  ]);

  final AppDatabase _db;
  final AudioStore _audioStore;
  final ScenarioRepository _scenarioRepo;

  /// 用于在清空全部数据时一并删除安全存储里的 API Key；为空时跳过。
  final SettingsRepository? _settingsRepository;

  Future<List<String>> _allAudioRefs() async {
    final rows = await _db.select(_db.practiceSessions).get();
    return rows
        .map((r) => r.audioRef)
        .where((r) => r.trim().isNotEmpty)
        .toSet()
        .toList();
  }

  /// 仅清理音频（音频文件与数据库兜底 Blob），保留文字报告与历史记录。
  Future<int> clearAudioOnly() async {
    final refs = await _allAudioRefs();
    for (final ref in refs) {
      try {
        await _audioStore.delete(ref);
      } catch (_) {}
    }
    await _db.clearAllAudio();
    return refs.length;
  }

  /// 清空全部本地数据，并重新写入 5 个预置场景。
  Future<void> clearAllData() async {
    final refs = await _allAudioRefs();
    for (final ref in refs) {
      try {
        await _audioStore.delete(ref);
      } catch (_) {}
    }
    await _db.clearAllData();
    // 数据库里的 AI 配置已清除，安全存储中的 API Key 也要一并删掉；
    // 清理失败不影响后续恢复预置场景。
    try {
      await _settingsRepository?.clearSecrets();
    } catch (_) {}
    await _scenarioRepo.ensureSeeded();
  }
}

final maintenanceServiceProvider = Provider<MaintenanceService>((ref) {
  return MaintenanceService(
    ref.watch(databaseProvider),
    ref.watch(audioStoreProvider),
    ref.watch(scenarioRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
  );
});
