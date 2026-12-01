import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/responsive.dart';

class OutlinedPillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? padding;
  final Color borderColor;
  final Color textColor;
  final Color? backgroundColor;

  const OutlinedPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.padding,
    this.borderColor = AppTheme.inkPrimary,
    this.textColor = AppTheme.inkPrimary,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = Responsive.isCompact(context);
    final effectivePadding = padding ??
        EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 16,
          vertical: 12,
        );

    return ClampedTextScale(
      child: Material(
        color: backgroundColor ?? Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(color: borderColor, width: 1.2),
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
                if (icon != null) ...[
                  Icon(icon, size: 18, color: textColor),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: AppTheme.bodyMedium(
                      color: textColor,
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
}
