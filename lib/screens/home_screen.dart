import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatter.dart';
import '../utils/responsive.dart';
import '../providers/qras_provider.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/floating_pill_nav.dart';
import '../widgets/outlined_pill_button.dart';
import '../widgets/pastel_card.dart';
import '../widgets/ring_gauge.dart';
import '../widgets/stat_tile.dart';
import '../widgets/state_views.dart';
import 'attendance_list_screen.dart';
import 'event_form_screen.dart';
import 'event_list_screen.dart';
import 'event_qr_screen.dart';
import 'participant_screen.dart';
import 'recap_screen.dart';
import 'scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;

  static const List<FloatingNavItem> _navItems = [
    FloatingNavItem(icon: Icons.grid_view_rounded, label: 'Beranda'),
    FloatingNavItem(icon: Icons.event_note_rounded, label: 'Kegiatan'),
    FloatingNavItem(icon: Icons.qr_code_scanner_rounded, label: 'Scan QR'),
    FloatingNavItem(icon: Icons.insights_rounded, label: 'Rekap'),
    FloatingNavItem(icon: Icons.groups_2_rounded, label: 'Peserta'),
  ];

  void _switchTab(int index) {
    setState(() => _currentTab = index);
  }

  @override
  Widget build(BuildContext context) {
    Widget activePage;
    switch (_currentTab) {
      case 1:
        activePage = const EventListScreen(isEmbedded: true);
        break;
      case 2:
        activePage = const ScannerScreen(isEmbedded: true);
        break;
      case 3:
        activePage = const RecapScreen(isEmbedded: true);
        break;
      case 4:
        activePage = const ParticipantScreen(isEmbedded: true);
        break;
      default:
        activePage = _DashboardHomeContent(onSelectTab: _switchTab);
    }

    final navSideInset = Responsive.isCompact(context) ? 12.0 : 16.0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(child: activePage),
          Positioned(
            left: navSideInset,
            right: navSideInset,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: Center(
                child: FloatingPillNav(
                  items: _navItems,
                  currentIndex: _currentTab,
                  onTap: _switchTab,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHomeContent extends StatelessWidget {
  final ValueChanged<int> onSelectTab;

  const _DashboardHomeContent({
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QrasProvider>();
    final events = provider.events;
    final participants = provider.participants;
    final latestEvent = events.isNotEmpty ? events.first : null;
    final isCompact = Responsive.isCompact(context);
    final textScale = Responsive.textScaleOf(context);
    final cardPad = isCompact ? 16.0 : 20.0;

    return SafeArea(
      child: ListView(
        padding: Responsive.pagePadding(context, hasFloatingNav: true),
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppTheme.inkPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.qr_code_2_rounded,
                        color: AppTheme.surfaceWhite,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'QRAS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.headingMedium(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Quick Responsible Attendance',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodySmall(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              BlackCircleButton.whiteHeader(
                icon: Icons.person_add_alt_1_rounded,
                onPressed: () => onSelectTab(4),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Kehadiran\nOrganisasi',
            style: AppTheme.headingXL(),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih peran Anda: Panitia menampilkan QR kegiatan, Peserta memindai QR untuk hadir.',
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 22),

          // Bento Grid Pilihan Mode: Mode Panitia & Mode Peserta
          LayoutBuilder(
            builder: (context, constraints) {
              final stackModeCards =
                  constraints.maxWidth < 300 ||
                  (constraints.maxWidth < 330 && textScale >= 1.3);

              final panitiaCard = _ModeBentoCard(
                backgroundColor: AppTheme.pastelSage,
                accentColor: AppTheme.highlightGreen,
                icon: Icons.admin_panel_settings_rounded,
                title: stackModeCards ? 'Mode Panitia' : 'Mode\nPanitia',
                description: 'Kelola kegiatan, tampilkan QR & ekspor CSV.',
                ctaLabel: 'Buka Kegiatan',
                padding: cardPad,
                onTap: () => onSelectTab(1),
              );

              final pesertaCard = _ModeBentoCard(
                backgroundColor: AppTheme.pastelPeriwinkle,
                accentColor: AppTheme.highlightBlue,
                icon: Icons.qr_code_scanner_rounded,
                title: stackModeCards ? 'Mode Peserta' : 'Mode\nPeserta',
                description: 'Pilih nama anggota lalu pindai kode QR.',
                ctaLabel: 'Mulai Scan',
                padding: cardPad,
                onTap: () => onSelectTab(2),
              );

              if (stackModeCards) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    panitiaCard,
                    const SizedBox(height: 12),
                    pesertaCard,
                  ],
                );
              }

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: panitiaCard),
                    SizedBox(width: isCompact ? 10 : 14),
                    Expanded(child: pesertaCard),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Baris Statistik Bento
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.event_available_rounded,
                    value: '${events.length}',
                    label: 'Total Kegiatan',
                    backgroundColor: AppTheme.pastelButter,
                    onTap: () => onSelectTab(1),
                  ),
                ),
                SizedBox(width: isCompact ? 10 : 14),
                Expanded(
                  child: StatTile(
                    icon: Icons.groups_2_rounded,
                    value: '${participants.length}',
                    label: 'Peserta Terdaftar',
                    backgroundColor: AppTheme.pastelLavender,
                    onTap: () => onSelectTab(4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Kartu Rekap Persentase Cepat
          PastelCard(
            backgroundColor: AppTheme.pastelPeach,
            hasBorder: false,
            padding: EdgeInsets.all(cardPad),
            onTap: () => onSelectTab(3),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stackGauge =
                    constraints.maxWidth < 260 ||
                    (isCompact && textScale >= 1.35);

                final gauge = RingGauge(
                  percentage: provider.averageAttendancePercentage,
                  centerLabel: provider.formattedAverageAttendancePercentage,
                  size: isCompact ? 76 : 86,
                  strokeWidth: 9,
                  activeColor: AppTheme.inkPrimary,
                  trackColor: AppTheme.surfaceWhite.withValues(alpha: 0.65),
                );

                final infoColumn = Column(
                  crossAxisAlignment: stackGauge
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rekap Kehadiran',
                      textAlign:
                          stackGauge ? TextAlign.center : TextAlign.start,
                      style: AppTheme.headingMedium(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pantau persentase kehadiran tiap anggota di seluruh kegiatan.',
                      textAlign:
                          stackGauge ? TextAlign.center : TextAlign.start,
                      style: AppTheme.bodySmall(
                        color: AppTheme.inkPrimary.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisSize:
                          stackGauge ? MainAxisSize.min : MainAxisSize.max,
                      children: [
                        Flexible(
                          child: Text(
                            'Lihat Rekap Lengkap',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodySmall(
                              color: AppTheme.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: AppTheme.inkPrimary,
                        ),
                      ],
                    ),
                  ],
                );

                if (stackGauge) {
                  return Column(
                    children: [
                      gauge,
                      const SizedBox(height: 14),
                      infoColumn,
                    ],
                  );
                }

                return Row(
                  children: [
                    gauge,
                    SizedBox(width: isCompact ? 14 : 18),
                    Expanded(child: infoColumn),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Kegiatan Terbaru / Pintasan Cepat
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kegiatan Terbaru',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.headingMedium(),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EventFormScreen(),
                    ),
                  );
                },
                child: Text(
                  '+ Buat Baru',
                  style: AppTheme.bodyMedium(
                    color: AppTheme.inkPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (provider.isLoading)
            const LoadingStateView(message: 'Memuat ringkasan kegiatan...')
          else if (provider.errorMessage != null)
            ErrorStateCard(
              message: provider.errorMessage!,
              onRetry: provider.loadAll,
            )
          else if (latestEvent == null)
            PastelCard(
              backgroundColor: AppTheme.surfaceWhite,
              padding: EdgeInsets.all(cardPad),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppTheme.pastelButter,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      color: AppTheme.inkPrimary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Belum Ada Kegiatan',
                          style: AppTheme.bodyLarge(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tambahkan kegiatan baru untuk membuat kode QR.',
                          style: AppTheme.bodySmall(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  BlackCircleButton(
                    icon: Icons.add_rounded,
                    size: 42,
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
            PastelCard(
              backgroundColor: AppTheme.surfaceWhite,
              padding: EdgeInsets.all(cardPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ClampedTextScale(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.pastelSage,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.pillRadius),
                            ),
                            child: Text(
                              '${AppFormatter.formatShortDate(latestEvent.date)} • ${latestEvent.startTime} WIB',
                              style: AppTheme.bodySmall(
                                color: AppTheme.statusHadirText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          'Kode: ${latestEvent.secretCode}',
                          style: AppTheme.bodySmall(
                            color: AppTheme.inkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    latestEvent.name,
                    style: AppTheme.headingLarge(),
                  ),
                  const SizedBox(height: 16),
                  ResponsiveActionRow(
                    first: OutlinedPillButton(
                      icon: Icons.fact_check_outlined,
                      label: 'Daftar Hadir',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AttendanceListScreen(event: latestEvent),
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
                            builder: (_) => EventQrScreen(event: latestEvent),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeBentoCard extends StatelessWidget {
  final Color backgroundColor;
  final Color accentColor;
  final IconData icon;
  final String title;
  final String description;
  final String ctaLabel;
  final double padding;
  final VoidCallback onTap;

  const _ModeBentoCard({
    required this.backgroundColor,
    required this.accentColor,
    required this.icon,
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.padding,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PastelCard(
      backgroundColor: backgroundColor,
      hasBorder: false,
      padding: EdgeInsets.all(padding),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: AppTheme.headingLarge(),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: AppTheme.bodySmall(
                  color: AppTheme.inkPrimary.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Flexible(
                child: Text(
                  ctaLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodySmall(
                    color: AppTheme.inkPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppTheme.inkPrimary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
