import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/responsive.dart';

class InitialAvatar extends StatelessWidget {
  final String name;
  final int colorSeed;
  final double size;

  const InitialAvatar({
    super.key,
    required this.name,
    this.colorSeed = 0,
    this.size = 44,
  });

  String get _initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts =
        trimmed.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.length == 1) {
      return parts[0].substring(0, 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.highlightPalette;
    final bgColor = palette[colorSeed.abs() % palette.length];

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: ClampedTextScale(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _initials,
            style: AppTheme.bodyMedium(
              color: AppTheme.inkPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
