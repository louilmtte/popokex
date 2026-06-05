import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Jauge de complétion circulaire dessinée au [CustomPainter] pour un rendu
/// net et performant (pas de superposition de widgets). Le progrès est animé
/// de 0 → valeur via un [TweenAnimationBuilder].
class CircularCompletionGauge extends StatelessWidget {
  const CircularCompletionGauge({
    super.key,
    required this.progress,
    this.size = 140,
    this.strokeWidth = 12,
    this.gradientColors = const [AppColors.accent, AppColors.accentSecondary],
    this.centerLabel,
    this.centerSubLabel,
  });

  /// Progression entre 0.0 et 1.0.
  final double progress;
  final double size;
  final double strokeWidth;
  final List<Color> gradientColors;
  final String? centerLabel;
  final String? centerSubLabel;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _GaugePainter(
              progress: value,
              strokeWidth: strokeWidth,
              gradientColors: gradientColors,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel ?? '${(value * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (centerSubLabel != null)
                    Text(
                      centerSubLabel!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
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

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.progress,
    required this.strokeWidth,
    required this.gradientColors,
  });

  final double progress;
  final double strokeWidth;
  final List<Color> gradientColors;

  static const double _startAngle = -math.pi / 2; // 12 h
  static const double _sweep = 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Piste de fond.
    final trackPaint = Paint()
      ..color = AppColors.surfaceOverlay
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _startAngle, _sweep, false, trackPaint);

    if (progress <= 0) return;

    // Arc de progression avec dégradé balayé.
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: _sweep,
        colors: gradientColors,
        transform: const GradientRotation(_startAngle),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _startAngle, _sweep * progress, false, progressPaint);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress ||
      old.strokeWidth != strokeWidth ||
      old.gradientColors != gradientColors;
}
