import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'buttons.dart';

/// 居中的加载占位。
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = '加载中…', this.padding = const EdgeInsets.symmetric(vertical: 48)});

  final String message;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GlassProgressIndicator.circular(size: 28, strokeWidth: 2.8, color: AppPalette.brand),
          const SizedBox(height: 14),
          Text(message, style: AppText.bodySoft),
        ],
      ),
    );
  }
}

/// 居中的空状态。
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppPalette.brand.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: AppPalette.brand),
          ),
          const SizedBox(height: 16),
          Text(title, style: AppText.h2, textAlign: TextAlign.center),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!, style: AppText.bodySoft, textAlign: TextAlign.center),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            PrimaryButton(label: actionLabel!, onTap: onAction, expand: false, compact: true),
          ],
        ],
      ),
    );
  }
}

/// 错误占位（带重试）。
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry, this.retryLabel = '重试'});

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppPalette.danger.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.circleAlert, size: 28, color: AppPalette.danger),
          ),
          const SizedBox(height: 16),
          Text('出了点问题', style: AppText.h2),
          const SizedBox(height: 6),
          Text(message, style: AppText.bodySoft, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 18),
            SecondaryButton(label: retryLabel, icon: LucideIcons.refreshCw, onTap: onRetry, compact: true),
          ],
        ],
      ),
    );
  }
}
