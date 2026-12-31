import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 全屏壁纸：中性的浅色纸面，近乎纯色，只有一层非常淡的纵向明暗过渡。
///
/// 液态玻璃功能层需要一点背景明暗才能折射出层次，但不需要彩色光斑：
/// 这里保持安静，让内容卡片与文字成为主角。
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, this.tint = AppPalette.brand});

  /// 保留参数以兼容旧调用；当前不用于着色，背景保持中性。
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8F8FA), AppPalette.canvas, Color(0xFFEAEAF0)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
      ),
    );
  }
}
