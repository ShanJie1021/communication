import 'package:material_ui/material_ui.dart';

/// 页面滚动容器：统一页边距、最大内容宽度与底部留白（避开悬浮 TabBar）。
///
/// [GlassScaffold] 默认 `extendBody: true`，body 从屏幕顶端开始排布、由叠加的
/// [GlassAppBar] 覆盖在内容之上，因此这里为顶部叠加状态栏与 AppBar（高 44）的占位，
/// 避免首屏内容被标题栏遮挡；向下滚动时内容仍会从玻璃标题栏下方穿过。
class PageScroll extends StatelessWidget {
  const PageScroll({
    super.key,
    required this.child,
    this.maxWidth = 640,
    this.bottomPadding = 124,
    this.top = 6,
    this.controller,
    this.appBarInset = true,
  });

  final Widget child;
  final double maxWidth;
  final double bottomPadding;
  final double top;
  final ScrollController? controller;

  /// 是否叠加状态栏与 AppBar 的顶部占位（默认开启，对应 GlassAppBar 默认 44 高）。
  final bool appBarInset;

  static const double _appBarHeight = 44;

  @override
  Widget build(BuildContext context) {
    final topInset = appBarInset
        ? MediaQuery.paddingOf(context).top + _appBarHeight + 12
        : 0.0;
    return SingleChildScrollView(
      controller: controller,
      padding: EdgeInsets.fromLTRB(20, topInset + top, 20, bottomPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

/// 一组内容之间的纵向间距辅助。
class AppGap extends StatelessWidget {
  const AppGap(this.height, {super.key});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}
