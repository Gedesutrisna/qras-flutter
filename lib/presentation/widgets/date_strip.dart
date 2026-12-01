import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/formatter.dart';
import '../../core/responsive.dart';

class DateStrip extends StatelessWidget {
  final List<DateTime> dates;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateSelected;
  final Set<String> eventIsoDates;

  const DateStrip({
    super.key,
    required this.dates,
    required this.selectedDate,
    required this.onDateSelected,
    this.eventIsoDates = const {},
  });

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final isAllSelected = selectedDate == null;

    return ClampedTextScale(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: () => onDateSelected(null),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(
                    minWidth: 66,
                    minHeight: 78,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isAllSelected
                        ? AppTheme.inkPrimary
                        : AppTheme.surfaceWhite,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isAllSelected
                          ? AppTheme.inkPrimary
                          : AppTheme.outlineThin,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_view_month_rounded,
                        size: 20,
                        color: isAllSelected
                            ? AppTheme.surfaceWhite
                            : AppTheme.textSecondary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Semua',
                        maxLines: 1,
                        softWrap: false,
                        style: AppTheme.bodySmall(
                          color: isAllSelected
                              ? AppTheme.surfaceWhite
                              : AppTheme.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ...dates.map((dt) {
                final iso = AppFormatter.toIsoDate(dt);
                final isSelected =
                    selectedDate != null && _isSameDay(dt, selectedDate!);
                final hasEvent = eventIsoDates.contains(iso);

                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: GestureDetector(
                    onTap: () => onDateSelected(isSelected ? null : dt),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      constraints: const BoxConstraints(
                        minWidth: 60,
                        minHeight: 78,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.inkPrimary
                            : AppTheme.surfaceWhite,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.inkPrimary
                              : AppTheme.outlineThin,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppFormatter.shortDayName(dt),
                            maxLines: 1,
                            softWrap: false,
                            style: AppTheme.bodySmall(
                              color: isSelected
                                  ? AppTheme.surfaceWhite.withValues(alpha: 0.75)
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${dt.day}',
                            maxLines: 1,
                            softWrap: false,
                            style: AppTheme.headingMedium(
                              color: isSelected
                                  ? AppTheme.surfaceWhite
                                  : AppTheme.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasEvent
                                  ? (isSelected
                                      ? AppTheme.highlightYellow
                                      : AppTheme.highlightOrange)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
