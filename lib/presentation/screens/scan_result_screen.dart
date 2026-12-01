import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/formatter.dart';
import '../../core/responsive.dart';
import '../../domain/models/attendance.dart';
import '../../domain/models/scan_result.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/outlined_pill_button.dart';
import '../widgets/pastel_card.dart';
import '../widgets/status_pill.dart';

class ScanResultScreen extends StatelessWidget {
  final ScanEvaluationResult result;

  const ScanResultScreen({
    super.key,
    required this.result,
  });

  Color get _heroBgColor {
    switch (result.status) {
      case AttendanceStatus.hadir:
        return AppTheme.pastelSage;
      case AttendanceStatus.terlambat:
        return AppTheme.pastelButter;
      case AttendanceStatus.ditolak:
      case AttendanceStatus.belumHadir:
        return AppTheme.statusDitolakBg;
    }
  }

  Color get _heroAccentColor {
    switch (result.status) {
      case AttendanceStatus.hadir:
        return AppTheme.highlightGreen;
      case AttendanceStatus.terlambat:
        return AppTheme.highlightOrange;
      case AttendanceStatus.ditolak:
      case AttendanceStatus.belumHadir:
        return AppTheme.highlightPink;
    }
  }

  IconData get _heroIcon {
    switch (result.status) {
      case AttendanceStatus.hadir:
        return Icons.verified_rounded;
      case AttendanceStatus.terlambat:
        return Icons.schedule_rounded;
      case AttendanceStatus.ditolak:
      case AttendanceStatus.belumHadir:
        return Icons.cancel_rounded;
    }
  }

  String get _headlineText {
    switch (result.status) {
      case AttendanceStatus.hadir:
        return 'Presensi Berhasil!';
      case AttendanceStatus.terlambat:
        return 'Tercatat Terlambat';
      case AttendanceStatus.ditolak:
      case AttendanceStatus.belumHadir:
        return 'Presensi Ditolak';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanIso = result.scannedAt?.toIso8601String();
    final isCompact = Responsive.isCompact(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BlackCircleButton.whiteHeader(
                    icon: Icons.close_rounded,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Flexible(child: StatusPill(status: result.status)),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                _headlineText,
                style: AppTheme.headingXL(),
              ),
              const SizedBox(height: 8),
              Text(
                result.message,
                style: AppTheme.bodyLarge(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: PastelCard(
                  backgroundColor: _heroBgColor,
                  hasBorder: false,
                  padding: EdgeInsets.all(isCompact ? 20 : 24),
                  child: Column(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: _heroAccentColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _heroIcon,
                          size: 44,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      StatusPill(
                        status: result.status,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        result.message,
                        textAlign: TextAlign.center,
                        style: AppTheme.headingMedium(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              PastelCard(
                backgroundColor: AppTheme.surfaceWhite,
                padding: EdgeInsets.all(isCompact ? 18 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rincian Pemindaian',
                      style: AppTheme.headingMedium(),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      label: 'Peserta',
                      value: result.participant != null
                          ? '${result.participant!.name} (${result.participant!.memberId})'
                          : '-',
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Kegiatan',
                      value: result.event?.name ?? 'Tidak teridentifikasi',
                    ),
                    if (result.event != null) ...[
                      const Divider(height: 24),
                      _DetailRow(
                        label: 'Jadwal Mulai',
                        value:
                            '${AppFormatter.formatShortDate(result.event!.date)} • ${result.event!.startTime} WIB',
                      ),
                    ],
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Waktu Scan',
                      value: '${AppFormatter.formatScanTime(scanIso)} WIB',
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Penyimpanan',
                      value: result.isAccepted
                          ? 'Tersimpan di database lokal'
                          : 'Ditolak (tidak disimpan sebagai kehadiran)',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ResponsiveActionRow(
                spacing: 12,
                first: OutlinedPillButton(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan Lagi',
                  onPressed: () => Navigator.of(context).pop('rescan'),
                ),
                second: BlackCircleButton(
                  icon: Icons.check_rounded,
                  label: 'Selesai',
                  onPressed: () => Navigator.of(context).pop('done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 2,
          fit: FlexFit.tight,
          child: Text(
            label,
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTheme.bodyMedium(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
