import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'features/scenarios/data/scenario_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();

  final db = AppDatabase();
  await ScenarioRepository(db).ensureSeeded();
  // 分析只在当前进程内执行：上次进程被关闭 / 回收时残留的「分析中」记录不会再有结果，
  // 启动时统一标记为失败并写明原因，记录页与报告页随之给出重试入口，避免一直转圈。
  await db.failStaleAnalyzingSessions(
    errorMessage: '上次分析没有完成（App 被关闭或系统中断），请重试。',
    updatedAt: DateTime.now().millisecondsSinceEpoch,
  );

  runApp(
    LiquidGlassWidgets.wrap(
      // 采用模拟器校准的 iOS 26 Liquid Glass 光学参数（Apple 液态玻璃）。
      theme: const GlassThemeData.ios26(),
      brightnessResolver: Theme.maybeBrightnessOf,
      child: ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const App(),
      ),
    ),
  );
}
