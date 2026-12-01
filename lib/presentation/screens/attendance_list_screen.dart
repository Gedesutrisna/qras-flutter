import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_theme.dart';
import '../../core/formatter.dart';
import '../../core/responsive.dart';
import '../../domain/models/attendance.dart';
import '../../domain/models/event.dart';
import '../../domain/models/participant_recap.dart';
import '../providers/qras_provider.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/initial_avatar.dart';
import '../widgets/pastel_card.dart';
import '../widgets/segmented_pills.dart';
import '../widgets/stat_tile.dart';
import '../widgets/status_pill.dart';

class AttendanceListScreen extends StatefulWidget {
  final EventModel event;

  const AttendanceListScreen({
    super.key,
    required this.event,
  });

  @override
  State<AttendanceListScreen> createState() => _AttendanceListScreenState();
}

class _AttendanceListScreenState extends State<AttendanceListScreen> {
  int _selectedFilterIndex = 0;
  bool _isExporting = false;

  static const List<String> _filters = [
    'Semua',
    'Hadir',
    'Terlambat',
    'Belum Hadir',
  ];

  List<ParticipantAttendanceItem> _applyFilter(
    List<ParticipantAttendanceItem> roster,
  ) {
    switch (_selectedFilterIndex) {
      case 1:
        return roster
            .where((item) => item.status == AttendanceStatus.hadir)
            .toList();
      case 2:
        return roster
            .where((item) => item.status == AttendanceStatus.terlambat)
            .toList();
      case 3:
        return roster
            .where((item) => item.status == AttendanceStatus.belumHadir)
            .toList();
      default:
        return roster;
    }
  }

  /// Fitur Bonus Wajib: Ekspor daftar hadir ke CSV
  /// Kolom: kegiatan, peserta, id_peserta, status, waktu_scan
  /// Lalu bagikan lewat share_plus.
  Future<void> _exportCsv(List<ParticipantAttendanceItem> roster) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final rows = <List<dynamic>>[
        ['kegiatan', 'peserta', 'id_peserta', 'status', 'waktu_scan'],
        for (final item in roster)
          [
            widget.event.name,
            item.participant.name,
            item.participant.memberId,
            item.status.label,
            AppFormatter.formatCsvScanTime(item.scannedAt),
          ],
      ];

      final csvData = const ListToCsvConverter().convert(rows);
      final tempDir = await getTemporaryDirectory();
      final safeName = widget.event.name
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
          .replaceAll(RegExp(r'^_|_$'), '');
      final fileName =
          'daftar_hadir_${safeName.isEmpty ? 'kegiatan' : safeName}_${widget.event.date}.csv';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsString(csvData);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          subject: 'Daftar Hadir - ${widget.event.name}',
          text:
              'Daftar Hadir kegiatan ${widget.event.name} (${widget.event.date})',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor CSV: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QrasProvider>();
    final eventId = widget.event.id ?? 0;
    final roster = provider.getEventAttendanceRoster(eventId);
    final summary = provider.getEventSummaryCounts(eventId);
    final filteredRoster = _applyFilter(roster);
    final isCompact = Responsive.isCompact(context);
    final textScale = Responsive.textScaleOf(context);

    final hadirCount = summary[AttendanceStatus.hadir] ?? 0;
    final terlambatCount = summary[AttendanceStatus.terlambat] ?? 0;
    final belumHadirCount = summary[AttendanceStatus.belumHadir] ?? 0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: Responsive.pagePadding(context),
          children: [
            Row(
              children: [
                BlackCircleButton.whiteHeader(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: BlackCircleButton(
                      icon: Icons.ios_share_rounded,
                      label: _isExporting ? 'Mengekspor...' : 'Ekspor CSV',
                      onPressed:
                          _isExporting ? null : () => _exportCsv(roster),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Daftar Hadir\nKegiatan',
              style: AppTheme.headingXL(),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.event.name} • ${AppFormatter.formatShortDate(widget.event.date)} (${widget.event.startTime} WIB)',
              style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final hadirTile = StatTile(
                  icon: Icons.check_circle_outline_rounded,
                  value: '$hadirCount',
                  label: 'Hadir',
                  backgroundColor: AppTheme.pastelSage,
                );
                final terlambatTile = StatTile(
                  icon: Icons.access_time_rounded,
                  value: '$terlambatCount',
                  label: 'Terlambat',
                  backgroundColor: AppTheme.pastelButter,
                );
                final belumHadirTile = StatTile(
                  icon: Icons.person_off_outlined,
                  value: '$belumHadirCount',
                  label: 'Belum Hadir',
                  backgroundColor: AppTheme.statusBelumHadirBg,
                );

                final canFitThree =
                    constraints.maxWidth >= 340 && textScale <= 1.25;

                if (canFitThree) {
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: hadirTile),
                        const SizedBox(width: 10),
                        Expanded(child: terlambatTile),
                        const SizedBox(width: 10),
                        Expanded(child: belumHadirTile),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: hadirTile),
                          const SizedBox(width: 10),
                          Expanded(child: terlambatTile),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    belumHadirTile,
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            SegmentedPills(
              options: _filters,
              selectedIndex: _selectedFilterIndex,
              onSelected: (index) {
                setState(() => _selectedFilterIndex = index);
              },
            ),
            const SizedBox(height: 16),
            if (filteredRoster.isEmpty)
              PastelCard(
                backgroundColor: AppTheme.surfaceWhite,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppTheme.pastelPeriwinkle,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.assignment_ind_outlined,
                        size: 36,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      roster.isEmpty
                          ? 'Belum Ada Peserta Terdaftar'
                          : 'Tidak Ada Data pada Filter Ini',
                      textAlign: TextAlign.center,
                      style: AppTheme.headingMedium(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      roster.isEmpty
                          ? 'Tambahkan peserta di menu Kelola Peserta untuk melihat daftar hadir.'
                          : 'Pilih tab status lain untuk melihat peserta.',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              )
            else
              PastelCard(
                backgroundColor: AppTheme.surfaceWhite,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredRoster.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    indent: 72,
                    endIndent: 18,
                  ),
                  itemBuilder: (context, index) {
                    final item = filteredRoster[index];
                    final scanTimeLabel = item.scannedAt != null
                        ? 'Scan: ${AppFormatter.formatScanTime(item.scannedAt)} WIB'
                        : 'Belum melakukan scan';
                    final stackStatusBelow = isCompact && textScale >= 1.3;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        crossAxisAlignment: stackStatusBelow
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          InitialAvatar(
                            name: item.participant.name,
                            colorSeed: item.participant.id ?? index,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.participant.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.bodyLarge(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.participant.memberId} • $scanTimeLabel',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.bodySmall(),
                                ),
                                if (stackStatusBelow) ...[
                                  const SizedBox(height: 8),
                                  StatusPill(status: item.status),
                                ],
                              ],
                            ),
                          ),
                          if (!stackStatusBelow) ...[
                            const SizedBox(width: 8),
                            StatusPill(status: item.status),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
