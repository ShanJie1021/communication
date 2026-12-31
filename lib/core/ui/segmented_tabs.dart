import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SegmentItem {
  const SegmentItem({required this.label, this.icon});

  final String label;
  final IconData? icon;
}

/// 分段选择：直接使用 liquid_glass_widgets 的 [GlassSegmentedControl]（iOS 26 液态玻璃分段控件）。
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.enabled = true,
    this.color = AppPalette.brand,
  });

  final List<SegmentItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool enabled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // 库对「图标 + 文字」分段采用竖排（图标 16 + 间距 2 + 文字一行）；固定 44 高时
    // 中文字体的行盒会把文字底部挤出胶囊，因此带图标时用 56，纯文字保持 44。
    final hasIcon = items.any((item) => item.icon != null);
    return GlassSegmentedControl(
      segments: [
        for (final item in items)
          GlassSegment(
            label: item.label,
            icon: item.icon == null ? null : Icon(item.icon, size: 16),
          ),
      ],
      selectedIndex: selectedIndex.clamp(0, items.length - 1),
      onSegmentSelected: (i) {
        if (enabled) onChanged(i);
      },
      enabled: enabled,
      height: hasIcon ? 56 : 44,
      selectedTextStyle: const TextStyle(
        fontSize: 14.5,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: AppPalette.ink,
      ),
      unselectedTextStyle: const TextStyle(
        fontSize: 14.5,
        height: 1.2,
        fontWeight: FontWeight.w500,
        color: AppPalette.inkSoft,
      ),
      selectedIconColor: color,
      unselectedIconColor: AppPalette.inkSoft,
      activeSelectedColor: color,
      indicatorPinchStrength: 0.35,
      glowRadius: 0,
    );
  }
}
