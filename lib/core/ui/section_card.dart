import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 玻璃内容卡片：直接使用 liquid_glass_widgets 的 [GlassContainer]，
/// 形状采用 Apple 连续曲率圆角 [LiquidRoundedSuperellipse]。
/// 不在卡片里再叠加独立图层（useOwnLayer=false），由外层 GlassScaffold 统一合成。
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.tint,
    this.radius = 24,
    this.margin = EdgeInsets.zero,
    this.settings,
    this.quality,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// 给玻璃体染上一层颜色（提示框、高亮块）；不传即标准液态玻璃。
  final Color? tint;
  final double radius;
  final EdgeInsetsGeometry margin;
  final LiquidGlassSettings? settings;
  final GlassQuality? quality;

  @override
  Widget build(BuildContext context) {
    final effectiveSettings =
        settings ??
        (tint == null
            ? null
            : LiquidGlassSettings(
                thickness: 16,
                blur: 6,
                glassColor: tint!.withValues(alpha: 0.10),
                saturation: 1.15,
                lightIntensity: 0.50,
              ));
    Widget glass = GlassContainer(
      shape: LiquidRoundedSuperellipse(borderRadius: radius),
      padding: padding,
      settings: effectiveSettings,
      quality: quality,
      child: child,
    );
    if (onTap != null) {
      glass = Semantics(
        button: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: glass,
          ),
        ),
      );
    }
    if (margin != EdgeInsets.zero) {
      glass = Padding(padding: margin, child: glass);
    }
    return glass;
  }
}

/// 卡片内部的半透明凹槽（嵌套面板 / 提示框），比玻璃卡片更轻，不再额外模糊。
class GlassWell extends StatelessWidget {
  const GlassWell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 18,
    this.tint,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? tint;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tint == null
            ? Colors.white.withValues(alpha: 0.55)
            : tint!.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color:
              borderColor ??
              (tint == null ? AppPalette.line : tint!.withValues(alpha: 0.22)),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

/// 卡片标题行：图标 + 标题 + 右侧可选操作。
class CardHeader extends StatelessWidget {
  const CardHeader({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final Color? iconColor;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tinted = iconColor != null;
    final color = iconColor ?? AppPalette.inkSoft;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tinted
                  ? color.withValues(alpha: 0.10)
                  : AppPalette.ink.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.h2),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(subtitle!, style: AppText.caption),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}
