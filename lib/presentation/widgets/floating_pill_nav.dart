import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/responsive.dart';

class FloatingNavItem {
  final IconData icon;
  final String label;

  const FloatingNavItem({
    required this.icon,
    required this.label,
  });
}

class FloatingPillNav extends StatelessWidget {
  final List<FloatingNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingPillNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCompactScreen = Responsive.isCompact(context);

    return ClampedTextScale(
      maxScale: 1.25,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Responsive.maxContentWidth,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showActiveLabel =
                !isCompactScreen && constraints.maxWidth >= 330;

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.surfaceWhite,
                borderRadius: BorderRadius.circular(AppTheme.pillRadius),
                border: Border.all(color: AppTheme.outlineThin, width: 1.2),
              ),
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final isSelected = index == currentIndex;
                  final displayLabel = isSelected && showActiveLabel;

                  return Expanded(
                    flex: displayLabel ? 2 : 1,
                    child: Tooltip(
                      message: item.label,
                      child: GestureDetector(
                        onTap: () => onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          padding: EdgeInsets.symmetric(
                            horizontal: displayLabel ? 10 : 6,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.inkPrimary
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(AppTheme.pillRadius),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Icon(
                                item.icon,
                                size: 20,
                                color: isSelected
                                    ? AppTheme.surfaceWhite
                                    : AppTheme.textSecondary,
                              ),
                              if (displayLabel) ...[
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                    style: AppTheme.bodySmall(
                                      color: AppTheme.surfaceWhite,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }
}
