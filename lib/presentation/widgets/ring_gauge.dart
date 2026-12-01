import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/responsive.dart';

class RingGauge extends StatelessWidget {
  final double percentage; // 0..100
  final String centerLabel;
  final String? subLabel;
  final double size;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  const RingGauge({
    super.key,
    required this.percentage,
    required this.centerLabel,
    this.subLabel,
    this.size = 110,
    this.strokeWidth = 11,
    this.activeColor = AppTheme.inkPrimary,
    this.trackColor = AppTheme.outlineThin,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0.0, 100.0);
    return ClampedTextScale(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingGaugePainter(
            progress: clamped / 100.0,
            strokeWidth: strokeWidth,
            activeColor: activeColor,
            trackColor: trackColor,
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(strokeWidth + 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerLabel,
                      maxLines: 1,
                      softWrap: false,
                      style: AppTheme.headingMedium(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subLabel!,
                        maxLines: 1,
                        softWrap: false,
                        style: AppTheme.bodySmall(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingGaugePainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  _RingGaugePainter({
    required this.progress,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
