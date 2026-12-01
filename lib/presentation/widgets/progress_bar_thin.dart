import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class ProgressBarThin extends StatelessWidget {
  final double percentage; // 0..100
  final double height;
  final Color activeColor;
  final Color trackColor;

  const ProgressBarThin({
    super.key,
    required this.percentage,
    this.height = 8,
    this.activeColor = AppTheme.inkPrimary,
    this.trackColor = AppTheme.statusBelumHadirBg,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = (percentage.clamp(0.0, 100.0)) / 100.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.pillRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ColoredBox(
          color: trackColor,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              child: Container(
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(AppTheme.pillRadius),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
