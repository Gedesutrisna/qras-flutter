import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/responsive.dart';
import '../../domain/models/attendance.dart';

class StatusPill extends StatelessWidget {
  final AttendanceStatus status;
  final String? customLabel;
  final EdgeInsetsGeometry padding;

  const StatusPill({
    super.key,
    required this.status,
    this.customLabel,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
  });

  Color get _bgColor {
    switch (status) {
      case AttendanceStatus.hadir:
        return AppTheme.statusHadirBg;
      case AttendanceStatus.terlambat:
        return AppTheme.statusTerlambatBg;
      case AttendanceStatus.ditolak:
        return AppTheme.statusDitolakBg;
      case AttendanceStatus.belumHadir:
        return AppTheme.statusBelumHadirBg;
    }
  }

  Color get _textColor {
    switch (status) {
      case AttendanceStatus.hadir:
        return AppTheme.statusHadirText;
      case AttendanceStatus.terlambat:
        return AppTheme.statusTerlambatText;
      case AttendanceStatus.ditolak:
        return AppTheme.statusDitolakText;
      case AttendanceStatus.belumHadir:
        return AppTheme.statusBelumHadirText;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClampedTextScale(
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(AppTheme.pillRadius),
        ),
        child: Text(
          customLabel ?? status.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: AppTheme.bodySmall(
            color: _textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
