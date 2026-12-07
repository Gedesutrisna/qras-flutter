import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../models/attendance_status.dart';
import '../providers/qras_provider.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/initial_avatar.dart';
import '../widgets/pastel_card.dart';
import '../widgets/progress_bar_thin.dart';
import '../widgets/ring_gauge.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';

class RecapScreen extends StatelessWidget {
  final bool isEmbedded;

  const RecapScreen({
    super.key,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QrasProvider>();
    final recaps = provider.participantRecaps;
    final totalEvents = provider.events.length;
    final avgPct = provider.averageAttendancePercentage;
    final formattedAvg = provider.formattedAverageAttendancePercentage;
    final isCompact = Responsive.isCompact(context);
    final textScale = Responsive.textScaleOf(context);

    final body = SafeArea(
      child: ListView(
        padding: Responsive.pagePadding(
          context,
          hasFloatingNav: isEmbedded,
        ),
        children: [
          if (!isEmbedded)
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
                    child: ClampedTextScale(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceWhite,
                          borderRadius:
                              BorderRadius.circular(AppTheme.pillRadius),
                          border: Border.all(color: AppTheme.outlineThin),
                        ),
                        child: Text(
                          '$totalEvents Kegiatan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.bodySmall(
                            color: AppTheme.inkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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
                        color: AppTheme.pastelSage,
                        borderRadius:
                            BorderRadius.circular(AppTheme.pillRadius),
                      ),
                      child: Text(
                        'Analitik Kehadiran',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall(
                          color: AppTheme.statusHadirText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  ClampedTextScale(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceWhite,
                        borderRadius:
                            BorderRadius.circular(AppTheme.pillRadius),
                        border: Border.all(color: AppTheme.outlineThin),
                      ),
                      child: Text(
                        '$totalEvents Kegiatan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall(
                          color: AppTheme.inkPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Text(
            'Rekap\nPersentase',
            style: AppTheme.headingXL(),
          ),
          const SizedBox(height: 6),
          Text(
            'Rumus: (Hadir + Terlambat) / Total Kegiatan × 100%, diurutkan dari tertinggi.',
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 20),
          PastelCard(
            backgroundColor: AppTheme.pastelPeriwinkle,
            hasBorder: false,
            padding: EdgeInsets.all(isCompact ? 18 : 22),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stackGauge = constraints.maxWidth < 280 ||
                    (isCompact && textScale >= 1.3);

                final gauge = RingGauge(
                  percentage: avgPct,
                  centerLabel: formattedAvg,
                  subLabel: 'Rata-rata',
                  size: isCompact ? 96 : 112,
                  strokeWidth: 10,
                  activeColor: AppTheme.inkPrimary,
                  trackColor: AppTheme.surfaceWhite.withValues(alpha: 0.65),
                );

                final summaryColumn = Column(
                  crossAxisAlignment: stackGauge
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Organisasi',
                      textAlign:
                          stackGauge ? TextAlign.center : TextAlign.start,
                      style: AppTheme.headingMedium(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${recaps.length} peserta terdaftar dalam $totalEvents kegiatan.',
                      textAlign:
                          stackGauge ? TextAlign.center : TextAlign.start,
                      style: AppTheme.bodyMedium(
                        color: AppTheme.inkPrimary.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClampedTextScale(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceWhite,
                          borderRadius:
                              BorderRadius.circular(AppTheme.pillRadius),
                        ),
                        child: Text(
                          totalEvents == 0
                              ? 'Belum ada kegiatan (0,0%)'
                              : 'Presisi 1 desimal koma',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.bodySmall(
                            color: AppTheme.inkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                );

                if (stackGauge) {
                  return Column(
                    children: [
                      gauge,
                      const SizedBox(height: 14),
                      summaryColumn,
                    ],
                  );
                }

                return Row(
                  children: [
                    gauge,
                    SizedBox(width: isCompact ? 14 : 20),
                    Expanded(child: summaryColumn),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          if (provider.isLoading)
            const LoadingStateView(message: 'Memuat rekap persentase...')
          else if (provider.errorMessage != null)
            ErrorStateCard(
              message: provider.errorMessage!,
              onRetry: provider.loadAll,
            )
          else if (recaps.isEmpty)
            PastelCard(
              backgroundColor: AppTheme.surfaceWhite,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppTheme.pastelButter,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 36,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum Ada Data Peserta',
                    textAlign: TextAlign.center,
                    style: AppTheme.headingMedium(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tambahkan peserta terlebih dahulu untuk melihat rekap persentase kehadiran.',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            )
          else
            PastelCard(
              backgroundColor: AppTheme.surfaceWhite,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recaps.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  indent: 18,
                  endIndent: 18,
                ),
                itemBuilder: (context, index) {
                  final item = recaps[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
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
                                    '${item.participant.memberId} • ${item.attendedCount} dari ${item.totalEvents} kegiatan',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.bodySmall(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ClampedTextScale(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.inkPrimary,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.pillRadius,
                                  ),
                                ),
                                child: Text(
                                  item.formattedPercentage,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: AppTheme.bodyMedium(
                                    color: AppTheme.surfaceWhite,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ProgressBarThin(
                          percentage: item.percentage,
                          activeColor: item.percentage >= 75
                              ? AppTheme.highlightGreen
                              : (item.percentage >= 50
                                  ? AppTheme.highlightOrange
                                  : AppTheme.highlightPink),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            StatusPill(
                              status: AttendanceStatus.hadir,
                              customLabel: 'Hadir: ${item.hadirCount}',
                            ),
                            StatusPill(
                              status: AttendanceStatus.terlambat,
                              customLabel: 'Terlambat: ${item.terlambatCount}',
                            ),
                            StatusPill(
                              status: AttendanceStatus.belumHadir,
                              customLabel:
                                  'Belum Hadir: ${item.belumHadirCount}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );

    if (isEmbedded) {
      return body;
    }

    return Scaffold(
      body: body,
    );
  }
}
