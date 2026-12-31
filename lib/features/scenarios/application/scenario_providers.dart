import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../data/scenario_repository.dart';

final scenarioRepositoryProvider = Provider<ScenarioRepository>((ref) {
  return ScenarioRepository(ref.watch(databaseProvider));
});

/// 场景选择首页：全部未归档场景（预置 + 自定义）。
final activeScenariosProvider = StreamProvider<List<ScenarioRow>>((ref) {
  return ref.watch(databaseProvider).watchScenarios();
});

/// 已归档场景（可在首页“已归档”面板中恢复）。
final archivedScenariosProvider = StreamProvider<List<ScenarioRow>>((ref) {
  return ref.watch(databaseProvider).watchScenarios(archived: true);
});

final allScenariosProvider = StreamProvider<List<ScenarioRow>>((ref) {
  return ref.watch(databaseProvider).watchAllScenarios();
});

final scenarioByIdProvider = StreamProvider.family<ScenarioRow?, String>((ref, id) {
  return ref.watch(databaseProvider).watchScenario(id);
});

final scenarioRevisionsProvider = StreamProvider.family<List<PromptRevisionRow>, String>((ref, scenarioId) {
  return ref.watch(databaseProvider).watchRevisions(scenarioId);
});
