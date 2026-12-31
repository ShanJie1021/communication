import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'app_background.dart';

/// 底部 Tab 页统一骨架：不设顶部标题栏，内容直接从状态栏下方开始。
///
/// 静止时顶部只露出页面背景与系统状态栏；页面上滑后由 [GlassScaffold] 的
/// 顶部边缘效果承接正文。应用固定浅色主题，这里显式声明深色状态栏图标。
class TabPageScaffold extends StatelessWidget {
  const TabPageScaffold({
    super.key,
    this.bottomBar,
    this.maxWidth = 840,
    this.top = 12,
    this.bottomPadding = 124,
    required this.children,
  });

  /// 底部悬浮 TabBar。
  final Widget? bottomBar;

  /// 内容区最大宽度。
  final double maxWidth;

  /// 状态栏下方额外留白。
  final double top;

  /// 内容底部留白（默认避开悬浮 TabBar）。
  final double bottomPadding;

  /// 页面内容。
  final List<Widget> children;

  static const SystemUiOverlayStyle _statusBarStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top + top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _statusBarStyle,
      child: GlassScaffold(
        background: const AppBackground(),
        bottomBar: bottomBar,
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, topInset, 20, bottomPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
