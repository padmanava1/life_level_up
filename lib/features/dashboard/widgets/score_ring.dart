import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ScoreRing extends StatelessWidget {
  final double percent; // 0.0 to 1.0
  final double size;

  const ScoreRing({super.key, required this.percent, this.size = 160});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: percent.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOutCubic,
          builder: (context, value, _) => CustomPaint(
            painter: _ScoreRingPainter(value),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(value * 100).round()}%',
                    style: AppTextStyles.displayLarge,
                  ),
                  Text(
                    'Daily Score',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double percent;

  const _ScoreRingPainter(this.percent);

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surfaceAlt
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    if (percent > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * percent,
        false,
        Paint()
          ..color = AppColors.dashboard
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );

      // Glow effect at arc tip
      final tipAngle = -math.pi / 2 + 2 * math.pi * percent;
      final tipX = center.dx + radius * math.cos(tipAngle);
      final tipY = center.dy + radius * math.sin(tipAngle);
      canvas.drawCircle(
        Offset(tipX, tipY),
        strokeWidth / 2,
        Paint()..color = AppColors.dashboard.withOpacity(0.15)..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(_ScoreRingPainter old) => old.percent != percent;
}
