import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 底部悬浮液态玻璃 TabBar：场景 / 复盘 / 设置。
Widget buildAppTabBar(
  BuildContext context,
  int currentIndex,
  ValueChanged<int> onSelect,
) {
  return GlassTabBar.bottom(
    tabs: const [
      GlassTab(
        icon: Icon(LucideIcons.layoutGrid, size: 21),
        activeIcon: Icon(LucideIcons.layoutGrid, size: 21),
        label: '场景',
      ),
      GlassTab(
        icon: Icon(LucideIcons.history, size: 21),
        activeIcon: Icon(LucideIcons.history, size: 21),
        label: '复盘',
      ),
      GlassTab(
        icon: Icon(LucideIcons.settings, size: 21),
        activeIcon: Icon(LucideIcons.settings, size: 21),
        label: '设置',
      ),
    ],
    selectedIndex: currentIndex,
    onTabSelected: onSelect,
    selectedIconColor: AppPalette.brand,
    unselectedIconColor: AppPalette.inkSoft,
    selectedLabelColor: AppPalette.brandDeep,
    unselectedLabelColor: AppPalette.inkSoft,
    selectedLabelStyle: const TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
      color: AppPalette.brandDeep,
    ),
    unselectedLabelStyle: const TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
      color: AppPalette.inkSoft,
    ),
  );
}
