import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 小标签胶囊：非交互的轻玻璃胶囊（同色浅底 + 细描边 + 同色图标与文字）。
///
/// 早期版本用 `GlassChip`，但库 1.35 已将其标记为弃用，且在实时语音页的
/// `Wrap` 中实测会按错误的内在宽度收缩、把文字截成省略号；改为普通胶囊后
/// 宽度始终贴合内容，窄容器里会自然换行而不是截断。
class TagPill extends StatelessWidget {
  const TagPill({
    super.key,
    required this.label,
    this.color = AppPalette.inkSoft,
    this.icon,
    this.dense = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final iconSize = dense ? 12.0 : 14.0;
    // 品牌蓝只作填充色；落在文字和图标上时用更深的蓝，保证白底可读。
    final fg = color == AppPalette.brand ? AppPalette.brandDeep : color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 9 : 11,
        vertical: dense ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.16), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                fontSize: dense ? 12 : 13,
                fontWeight: FontWeight.w500,
                color: fg,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 可点击的筛选 / 选择胶囊：使用 [GlassToggle.button]（iOS 26/27 的原生胶囊切换控件），
/// 未选中为常规玻璃胶囊，选中为 [color] 着色的突出胶囊。
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.color = AppPalette.brand,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textColor = color == AppPalette.brand ? AppPalette.brandDeep : color;
    return GlassToggle.button(
      value: selected,
      onChanged: (_) => onTap(),
      label: label,
      icon: icon == null ? null : Icon(icon, size: 15),
      iconSize: 15,
      spacing: 5,
      activeColor: color.withValues(alpha: 0.18),
      activeForegroundColor: textColor,
      foregroundColor: AppPalette.ink,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? textColor : AppPalette.ink,
        height: 1.25,
      ),
      stretch: 0.25,
      glowRadius: 0,
    );
  }
}

/// 统计小格（数字 + 说明），用于会话 / 场景摘要。
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.color,
  });

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: color ?? AppPalette.ink,
            height: 1.15,
            letterSpacing: -0.2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 3),
        Text(label, style: AppText.caption),
      ],
    );
  }
}
