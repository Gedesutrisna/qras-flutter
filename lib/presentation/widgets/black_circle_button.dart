import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/responsive.dart';

class BlackCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? label;
  final double size;
  final EdgeInsetsGeometry? padding;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool hasBorder;

  const BlackCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.size = 48,
    this.padding,
    this.backgroundColor = AppTheme.inkPrimary,
    this.foregroundColor = AppTheme.surfaceWhite,
    this.hasBorder = false,
  });

  /// Konstruktor praktis untuk tombol ikon bulat putih di header layar.
  const BlackCircleButton.whiteHeader({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 44,
  })  : label = null,
        padding = null,
        backgroundColor = AppTheme.surfaceWhite,
        foregroundColor = AppTheme.inkPrimary,
        hasBorder = true;

  @override
  Widget build(BuildContext context) {
    if (label != null) {
      final isCompact = Responsive.isCompact(context);
      final effectivePadding = padding ??
          EdgeInsets.symmetric(
            horizontal: isCompact ? 14 : 18,
            vertical: 13,
          );

      return ClampedTextScale(
        child: Material(
          color: backgroundColor,
          shape: StadiumBorder(
            side: hasBorder
                ? const BorderSide(color: AppTheme.outlineThin, width: 1)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: effectivePadding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: foregroundColor, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: AppTheme.bodyMedium(
                        color: foregroundColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: backgroundColor,
        shape: CircleBorder(
          side: hasBorder
              ? const BorderSide(color: AppTheme.outlineThin, width: 1)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Icon(
            icon,
            color: foregroundColor,
            size: size * 0.45,
          ),
        ),
      ),
    );
  }
}
