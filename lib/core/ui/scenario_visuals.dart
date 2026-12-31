import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/scenarios/domain/scenario_models.dart';
import '../theme/app_theme.dart';

/// 场景图标键 → Lucide 图标。
IconData scenarioIcon(String key) {
  return switch (key) {
    'graduation-cap' => LucideIcons.graduationCap,
    'landmark' => LucideIcons.landmark,
    'briefcase' => LucideIcons.briefcase,
    'presentation' => LucideIcons.presentation,
    'handshake' => LucideIcons.handshake,
    'message-circle' => LucideIcons.messageCircle,
    'mic' => LucideIcons.mic,
    'users' => LucideIcons.users,
    _ => LucideIcons.messageCircle,
  };
}

const List<String> kScenarioIconLabels = [
  '学习',
  '政务',
  '求职',
  '汇报',
  '洽谈',
  '闲聊',
  '表达',
  '团队',
];

Color scenarioColor(String hex) => Color(hexToArgb(hex));

/// 分数 → 语义色。
Color scoreColor(int score) {
  if (score >= 85) return AppPalette.success;
  if (score >= 70) return AppPalette.brand;
  if (score >= 55) return AppPalette.warning;
  return AppPalette.danger;
}

/// 分数 → 评级文案。
String scoreLabel(int score) {
  if (score >= 90) return '优秀';
  if (score >= 80) return '良好';
  if (score >= 70) return '中等';
  if (score >= 60) return '待提升';
  return '需重点改进';
}

/// 严重度 → 颜色（高 / 中 / 低）。
Color severityColor(int severityIndex) {
  return switch (severityIndex) {
    0 => AppPalette.danger,
    1 => AppPalette.warning,
    _ => AppPalette.info,
  };
}

String formatDateTime(int ms) {
  if (ms <= 0) return '—';
  final dt = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  return DateFormat(dt.year == now.year ? 'MM月dd日 HH:mm' : 'yyyy年MM月dd日 HH:mm')
      .format(dt);
}

String formatDate(int ms) {
  if (ms <= 0) return '—';
  return DateFormat('yyyyMMdd').format(DateTime.fromMillisecondsSinceEpoch(ms));
}

String formatFullDateTime(int ms) {
  if (ms <= 0) return '—';
  return DateFormat('yyyy年MM月dd日 HH:mm:ss')
      .format(DateTime.fromMillisecondsSinceEpoch(ms));
}

/// 根据时间戳生成相对友好的日期分组标签：今天 / 昨天 / 具体日期。
String dayGroupLabel(int ms) {
  final dt = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(dt.year, dt.month, dt.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return '今天';
  if (diff == 1) return '昨天';
  if (diff < 7) return '$diff 天前';
  return DateFormat(dt.year == now.year ? 'MM月dd日' : 'yyyy年MM月dd日').format(dt);
}

/// 圆形分数环（自定义绘制，带入场动画）。
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.score,
    this.size = 124,
    this.stroke = 10,
    this.color,
    this.label = '综合得分',
  });

  final int score;
  final double size;
  final double stroke;
  final Color? color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0, 100);
    final ringColor = color ?? scoreColor(clamped);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped / 100),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: value,
              color: ringColor,
              stroke: stroke,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(value * 100).round()}',
                    style: TextStyle(
                      fontSize: size * 0.31,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.ink,
                      height: 1.0,
                      letterSpacing: -0.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: size * 0.095,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppPalette.line
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.stroke != stroke;
  }
}

/// 细长的维度得分条。
class ScoreBar extends StatelessWidget {
  const ScoreBar({super.key, required this.score, this.height = 8, this.color});

  final int score;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0, 100);
    final barColor = color ?? AppPalette.brand;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: AppPalette.line)),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: clamped / 100),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return FractionallySizedBox(
                  widthFactor: value,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
