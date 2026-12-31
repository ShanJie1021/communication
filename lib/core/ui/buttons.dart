import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 主按钮：liquid_glass_widgets 的 [GlassButton.custom]，着色实心胶囊（iOS 的 prominent 按钮）。
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.loading = false,
    this.enabled = true,
    this.expand = true,
    this.compact = false,
    this.color = AppPalette.brandDeep,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  final bool enabled;
  final bool expand;
  final bool compact;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading && onTap != null;
    final height = compact ? 44.0 : 52.0;
    final fill = active || loading
        ? color
        : AppPalette.inkFaint.withValues(alpha: 0.45);
    return GlassButton.custom(
      onTap: active ? onTap! : () {},
      enabled: active || loading,
      style: GlassButtonStyle.prominent,
      surfaceStyle: GlassSurfaceStyle.solid,
      color: fill,
      height: height,
      width: expand ? double.infinity : null,
      shape: LiquidRoundedRectangle(borderRadius: height / 2),
      glowColor: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 22),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else if (icon != null)
              Icon(icon, size: compact ? 16 : 18, color: Colors.white),
            if (loading || icon != null) SizedBox(width: compact ? 6 : 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 14.5 : 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: -0.1,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 次按钮：liquid_glass_widgets 的 [GlassButton.custom]，清澈玻璃胶囊（iOS 的 clear glass 按钮）。
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.enabled = true,
    this.expand = false,
    this.compact = false,
    this.foreground = AppPalette.ink,
    this.iconColor,
    this.background,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool enabled;
  final bool expand;
  final bool compact;
  final Color foreground;
  final Color? iconColor;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onTap != null;
    final height = compact ? 44.0 : 52.0;
    final fg = active ? foreground : AppPalette.inkFaint;
    return GlassButton.custom(
      onTap: active ? onTap! : () {},
      enabled: active,
      style: GlassButtonStyle.clear,
      surfaceStyle: background == null
          ? GlassSurfaceStyle.glass
          : GlassSurfaceStyle.solid,
      color: background,
      height: height,
      width: expand ? double.infinity : null,
      shape: LiquidRoundedRectangle(borderRadius: height / 2),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: compact ? 15 : 17,
                color: active ? (iconColor ?? foreground) : AppPalette.inkFaint,
              ),
              SizedBox(width: compact ? 6 : 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 14.5 : 15.5,
                  fontWeight: FontWeight.w500,
                  color: fg,
                  height: 1.2,
                  letterSpacing: -0.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 文字链接按钮：透明玻璃按钮样式，可带图标。
class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.color = AppPalette.brandDeep,
    this.fontSize = 14.5,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return GlassButton.custom(
      onTap: onTap ?? () {},
      enabled: onTap != null,
      style: GlassButtonStyle.transparent,
      height: 36,
      shape: LiquidRoundedRectangle(borderRadius: 18),
      stretch: 0.2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: fontSize + 1,
                color: onTap == null ? AppPalette.inkFaint : color,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: onTap == null ? AppPalette.inkFaint : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
