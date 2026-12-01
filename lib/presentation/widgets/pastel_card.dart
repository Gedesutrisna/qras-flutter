import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class PastelCard extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool hasBorder;
  final VoidCallback? onTap;

  const PastelCard({
    super.key,
    required this.child,
    this.backgroundColor = AppTheme.surfaceWhite,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = AppTheme.cardRadius,
    this.hasBorder = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: hasBorder
          ? const BorderSide(color: AppTheme.outlineThin, width: 1)
          : BorderSide.none,
    );

    return Material(
      color: backgroundColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            )
          : Padding(padding: padding, child: child),
    );
  }
}
