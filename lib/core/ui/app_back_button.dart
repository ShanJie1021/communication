import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 统一的玻璃返回键：有上一页就返回上一页；直接打开（深链 / 冷启动）时回到 [fallback]。
class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    required this.fallback,
    this.semanticLabel = '返回',
  });

  /// 无法返回上一页时的兜底路由。
  final String fallback;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return GlassIconButton(
      icon: const Icon(LucideIcons.arrowLeft, size: 20),
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(fallback);
        }
      },
      semanticLabel: semanticLabel,
    );
  }
}
