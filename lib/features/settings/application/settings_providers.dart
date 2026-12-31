import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/settings_repository.dart';
import '../domain/ai_config.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(databaseProvider));
});

/// 当前生效的 AI 配置（数据库缺少该键时回落到默认的两段式真实通道配置）。
final aiConfigProvider = StreamProvider<AiConfig>((ref) {
  return ref.watch(settingsRepositoryProvider).watchAiConfig();
});
