import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatter.dart';
import '../utils/responsive.dart';
import '../models/attendance_status.dart';
import '../models/event.dart';
import '../providers/qras_provider.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/date_strip.dart';
import '../widgets/outlined_pill_button.dart';
import '../widgets/pastel_card.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';
import 'attendance_list_screen.dart';
import 'event_form_screen.dart';
import 'event_qr_screen.dart';

class EventListScreen extends StatefulWidget {
  final bool isEmbedded;

  const EventListScreen({
    super.key,
    this.isEmbedded = false,
  });

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  DateTime? _selectedDate;

  List<DateTime> _buildStripDates(List<EventModel> events) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateSet = <String, DateTime>{};

    // Tambahkan rentang -3 hari s/d +7 hari dari hari ini
    for (int i = -3; i <= 7; i++) {
      final dt = today.add(Duration(days: i));
      dateSet[AppFormatter.toIsoDate(dt)] = dt;
    }

    // Pastikan semua tanggal kegiatan yang ada juga masuk ke strip
    for (final e in events) {
      try {
        final dt = DateTime.parse(e.date);
        final clean = DateTime(dt.year, dt.month, dt.day);
        dateSet[AppFormatter.toIsoDate(clean)] = clean;
      } catch (_) {}
    }

    final list = dateSet.values.toList()..sort((a, b) => a.compareTo(b));
    return list;
  }

  Future<void> _confirmDeleteEvent(EventModel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('Hapus Kegiatan?', style: AppTheme.headingMedium()),
        content: SingleChildScrollView(
          child: Text(
            'Hapus kegiatan "${event.name}" beserta seluruh data kehadirannya?',
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
        ),
        actions: [
          OutlinedPillButton(
            label: 'Batal',
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          BlackCircleButton(
            icon: Icons.delete_outline_rounded,
            label: 'Hapus',
            backgroundColor: AppTheme.statusDitolakText,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && event.id != null) {
      try {
        await context.read<QrasProvider>().deleteEvent(event.id!);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus kegiatan: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QrasProvider>();
    final allEvents = provider.events;
    final stripDates = _buildStripDates(allEvents);
    final eventIsoDates = allEvents.map((e) => e.date).toSet();
    final isCompact = Responsive.isCompact(context);

    final filteredEvents = _selectedDate == null
        ? allEvents
        : allEvents
            .where((e) => e.date == AppFormatter.toIsoDate(_selectedDate!))
            .toList();

    final body = SafeArea(
      child: ListView(
        padding: Responsive.pagePadding(
          context,
          hasFloatingNav: widget.isEmbedded,
        ),
        children: [
          if (!widget.isEmbedded)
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
                      icon: Icons.add_rounded,
                      label: 'Kegiatan Baru',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EventFormScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  ClampedTextScale(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.pastelButter,
                        borderRadius:
                            BorderRadius.circular(AppTheme.pillRadius),
                      ),
                      child: Text(
                        'Agenda Organisasi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall(
                          color: AppTheme.inkPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  BlackCircleButton(
                    icon: Icons.add_rounded,
                    label: 'Kegiatan Baru',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const EventFormScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Text(
            'Daftar\nKegiatan',
            style: AppTheme.headingXL(),
          ),
          const SizedBox(height: 6),
          Text(
            'Kelola jadwal kegiatan, tampilkan QR, atau periksa daftar hadir peserta.',
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 18),
          DateStrip(
            dates: stripDates,
            selectedDate: _selectedDate,
            eventIsoDates: eventIsoDates,
            onDateSelected: (dt) {
              setState(() => _selectedDate = dt);
            },
          ),
          const SizedBox(height: 20),
          if (provider.isLoading)
            const LoadingStateView(message: 'Memuat daftar kegiatan...')
          else if (provider.errorMessage != null)
            ErrorStateCard(
              message: provider.errorMessage!,
              onRetry: provider.loadAll,
            )
          else if (filteredEvents.isEmpty)
            PastelCard(
              backgroundColor: AppTheme.surfaceWhite,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: AppTheme.pastelSage,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.event_available_rounded,
                      size: 38,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    allEvents.isEmpty
                        ? 'Belum Ada Kegiatan'
                        : 'Tidak Ada Kegiatan di Tanggal Ini',
                    textAlign: TextAlign.center,
                    style: AppTheme.headingMedium(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    allEvents.isEmpty
                        ? 'Buat kegiatan pertama Anda untuk menampilkan kode QR presensi.'
                        : 'Ketuk "Semua" pada strip tanggal atau buat kegiatan baru.',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  BlackCircleButton(
                    icon: Icons.add_rounded,
                    label: 'Tambah Kegiatan',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const EventFormScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredEvents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final event = filteredEvents[index];
                final cardColor = AppTheme
                    .pastelPalette[index % AppTheme.pastelPalette.length];
                final counts = provider.getEventSummaryCounts(event.id ?? 0);
                final hadir = counts[AttendanceStatus.hadir] ?? 0;
                final terlambat = counts[AttendanceStatus.terlambat] ?? 0;

                return PastelCard(
                  backgroundColor: AppTheme.surfaceWhite,
                  padding: EdgeInsets.all(isCompact ? 16 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClampedTextScale(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cardColor,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.pillRadius,
                                      ),
                                    ),
                                    child: Text(
                                      '${AppFormatter.formatShortDate(event.date)} • ${event.startTime}',
                                      style: AppTheme.bodySmall(
                                        color: AppTheme.inkPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.statusBelumHadirBg,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.pillRadius,
                                      ),
                                    ),
                                    child: Text(
                                      'Kode: ${event.secretCode}',
                                      style: AppTheme.bodySmall(
                                        color: AppTheme.inkPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 160),
                            icon: const Icon(
                              Icons.more_horiz_rounded,
                              color: AppTheme.inkPrimary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            onSelected: (action) {
                              if (action == 'edit') {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EventFormScreen(existingEvent: event),
                                  ),
                                );
                              } else if (action == 'delete') {
                                _confirmDeleteEvent(event);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined, size: 18),
                                    SizedBox(width: 8),
                                    Text('Ubah Kegiatan'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: AppTheme.statusDitolakText,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Hapus Kegiatan',
                                      style: TextStyle(
                                        color: AppTheme.statusDitolakText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        event.name,
                        style: AppTheme.headingLarge(),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          StatusPill(
                            status: AttendanceStatus.hadir,
                            customLabel: '$hadir Hadir',
                          ),
                          StatusPill(
                            status: AttendanceStatus.terlambat,
                            customLabel: '$terlambat Terlambat',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ResponsiveActionRow(
                        first: OutlinedPillButton(
                          icon: Icons.list_alt_rounded,
                          label: 'Daftar Hadir',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AttendanceListScreen(event: event),
                              ),
                            );
                          },
                        ),
                        second: BlackCircleButton(
                          icon: Icons.qr_code_2_rounded,
                          label: 'Tampilkan QR',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => EventQrScreen(event: event),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );

    if (widget.isEmbedded) {
      return body;
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: body,
    );
  }
}
