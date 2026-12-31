import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '沟通复盘',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: buildAppTheme(),
      darkTheme: buildAppTheme(),
      themeMode: ThemeMode.light,
      // 应用文案全部为简体中文：显式声明 locale 与本地化代理，
      // 让 Material 组件内置文案保持中文。
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // 页面骨架使用 GlassScaffold（不是 Material 的 Scaffold），这里补一层透明 Material，
      // 为所有文字提供 Material 默认文字样式与 InkWell 载体，避免落到框架的调试下划线样式。
      builder: (context, child) => Material(
        type: MaterialType.transparency,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
