import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/responsive.dart';

class SegmentedPills extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const SegmentedPills({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ClampedTextScale(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(options.length, (index) {
            final isSelected = index == selectedIndex;
            return Padding(
              padding:
                  EdgeInsets.only(right: index == options.length - 1 ? 0 : 8),
              child: GestureDetector(
                onTap: () => onSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.inkPrimary
                        : AppTheme.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppTheme.pillRadius),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.inkPrimary
                          : AppTheme.outlineThin,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    options[index],
                    maxLines: 1,
                    softWrap: false,
                    style: AppTheme.bodyMedium(
                      color: isSelected
                          ? AppTheme.surfaceWhite
                          : AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
