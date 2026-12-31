import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 轻提示：统一走 GlassToast，顶部展示避免遮挡底部 TabBar。
void showAppToast(BuildContext context, String message, {bool error = false, bool info = false, bool warning = false}) {
  if (!context.mounted) return;
  final type = error
      ? GlassToastType.error
      : warning
          ? GlassToastType.warning
          : info
              ? GlassToastType.info
              : GlassToastType.success;
  final icon = error
      ? LucideIcons.circleAlert
      : warning
          ? LucideIcons.triangleAlert
          : info
              ? LucideIcons.info
              : LucideIcons.circleCheck;
  GlassToast.show(
    context,
    message: message,
    type: type,
    icon: Icon(icon, size: 18),
    position: GlassToastPosition.top,
    duration: const Duration(seconds: 3),
  );
}

/// 二次确认弹窗（GlassDialog）。返回 true 表示用户确认。
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = '确定',
  String cancelLabel = '取消',
  bool destructive = false,
}) async {
  final result = await GlassDialog.show<bool>(
    context: context,
    title: title,
    message: message,
    barrierDismissible: true,
    actions: [
      GlassDialogAction(
        label: cancelLabel,
        isCancel: true,
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(false),
      ),
      GlassDialogAction(
        label: confirmLabel,
        isPrimary: !destructive,
        isDestructive: destructive,
        tintColor: destructive ? AppPalette.danger : AppPalette.brand,
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
      ),
    ],
  );
  return result ?? false;
}

/// 单按钮提示弹窗。
Future<void> showMessageDialog(
  BuildContext context, {
  required String title,
  required String message,
  String buttonLabel = '知道了',
}) async {
  await GlassDialog.show<void>(
    context: context,
    title: title,
    message: message,
    barrierDismissible: true,
    actions: [
      GlassDialogAction(
        label: buttonLabel,
        isPrimary: true,
        tintColor: AppPalette.brand,
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
      ),
    ],
  );
}
