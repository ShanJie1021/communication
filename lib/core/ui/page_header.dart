import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_background.dart';
import 'page.dart';

/// 底部 Tab 页统一使用的「大标题」页面骨架。
///
/// 静止时顶部导航栏保持透明，只保留右侧操作按钮；页面标题以 [AppText.pageTitle]
/// 直接排在内容顶部，带一句 [subtitle]，避免每个 Tab 页顶部只剩一行孤立的小标题。
/// 页面上滑、大标题滚出视野后，导航栏中央渐显紧凑标题，并随滚动出现磨砂底层。
class LargeTitleScaffold extends StatefulWidget {
  const LargeTitleScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.bottomBar,
    this.maxWidth = 840,
    this.top = 0,
    this.bottomPadding = 124,
    required this.children,
  });

  /// 页面大标题，同时作为滚动后的导航栏标题。
  final String title;

  /// 大标题下方的一句话说明（可选）。
  final String? subtitle;

  /// 导航栏右侧操作按钮（例如场景页的「新建」）。
  final List<Widget> actions;

  /// 底部悬浮 TabBar。
  final Widget? bottomBar;

  /// 内容区最大宽度。
  final double maxWidth;

  /// 大标题上方额外留白。
  final double top;

  /// 内容底部留白（默认避开悬浮 TabBar）。
  final double bottomPadding;

  /// 页面内容（位于大标题下方）。
  final List<Widget> children;

  @override
  State<LargeTitleScaffold> createState() => _LargeTitleScaffoldState();
}

class _LargeTitleScaffoldState extends State<LargeTitleScaffold> {
  static const double _appBarHeight = 44;

  final ScrollController _scroll = ScrollController();
  final ValueNotifier<bool> _collapsed = ValueNotifier<bool>(false);

  /// 大标题滚出约 48 逻辑像素后，导航栏标题开始淡入。
  static const double _collapseOffset = 48;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final collapsed = _scroll.position.pixels > _collapseOffset;
    if (collapsed != _collapsed.value) _collapsed.value = collapsed;
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _collapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset =
        MediaQuery.paddingOf(context).top + _appBarHeight + 10 + widget.top;

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 静止时完全透明；滚到大标题之下后自动出现磨砂底层与细分隔线。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        centerTitle: true,
        title: ValueListenableBuilder<bool>(
          valueListenable: _collapsed,
          builder: (context, collapsed, _) {
            return ExcludeSemantics(
              excluding: !collapsed,
              child: AnimatedOpacity(
                opacity: collapsed ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Text(widget.title, style: AppText.navTitle),
              ),
            );
          },
        ),
        actions: widget.actions.isEmpty ? null : widget.actions,
      ),
      bottomBar: widget.bottomBar,
      body: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(20, topInset, 20, widget.bottomPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LargeTitleHeader(
                  title: widget.title,
                  subtitle: widget.subtitle,
                ),
                const AppGap(18),
                ...widget.children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 大标题区：标题 + 一句话说明。
class _LargeTitleHeader extends StatelessWidget {
  const _LargeTitleHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: AppText.pageTitle)),
          if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(subtitle!, style: AppText.pageSubtitle),
          ],
        ],
      ),
    );
  }
}
