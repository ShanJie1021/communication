import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// 让 Tab 页内部（空状态按钮等）也能切换底部导航分支。
class TabSwitchScope extends InheritedWidget {
  const TabSwitchScope({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required super.child,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static TabSwitchScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TabSwitchScope>();
  }

  @override
  bool updateShouldNotify(TabSwitchScope oldWidget) {
    return oldWidget.currentIndex != currentIndex || oldWidget.onSelect != onSelect;
  }
}

/// 底部导航外壳：把 go_router 的 StatefulNavigationShell 暴露给三个 Tab 页。
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TabSwitchScope(
      currentIndex: navigationShell.currentIndex,
      onSelect: _onSelect,
      child: navigationShell,
    );
  }
}
