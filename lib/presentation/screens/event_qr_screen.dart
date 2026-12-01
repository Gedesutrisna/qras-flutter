import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/app_theme.dart';
import '../../core/formatter.dart';
import '../../core/responsive.dart';
import '../../domain/models/event.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/outlined_pill_button.dart';
import '../widgets/pastel_card.dart';
import 'attendance_list_screen.dart';

class EventQrScreen extends StatelessWidget {
  final EventModel event;

  const EventQrScreen({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    final qrPayload = event.toQrPayload();
    final isCompact = Responsive.isCompact(context);
    final cardPad = Responsive.cardPadding(context);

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
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: ClampedTextScale(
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
                          'Mode Panitia • Tampilan QR',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.bodySmall(
                            color: AppTheme.statusHadirText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Kode QR\nKehadiran',
                style: AppTheme.headingXL(),
              ),
              const SizedBox(height: 6),
              Text(
                'Tampilkan layar ini kepada peserta untuk dipindai melalui menu Pemindai QR.',
                style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 22),
              PastelCard(
                backgroundColor: AppTheme.surfaceWhite,
                padding: EdgeInsets.all(cardPad),
                child: Column(
                  children: [
                    ClampedTextScale(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.pastelPeriwinkle,
                          borderRadius:
                              BorderRadius.circular(AppTheme.pillRadius),
                        ),
                        child: Text(
                          'ID Kegiatan #${event.id ?? '-'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.bodySmall(
                            color: AppTheme.inkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      event.name,
                      textAlign: TextAlign.center,
                      style: AppTheme.headingLarge(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppFormatter.formatFullDate(event.date)} • Mulai ${event.startTime} WIB',
                      textAlign: TextAlign.center,
                      style:
                          AppTheme.bodyMedium(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 22),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final framePadding = isCompact ? 14.0 : 20.0;
                        final qrSize = Responsive.qrSideLength(
                          availableWidth:
                              constraints.maxWidth - (framePadding * 2),
                          screenWidth: Responsive.widthOf(context),
                          screenHorizontalPadding:
                              (Responsive.horizontalPadding(context) * 2) +
                                  (cardPad * 2) +
                                  (framePadding * 2),
                        );

                        return Container(
                          padding: EdgeInsets.all(framePadding),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppTheme.outlineThin,
                              width: 1.5,
                            ),
                          ),
                          child: SizedBox.square(
                            dimension: qrSize,
                            child: QrImageView(
                              data: qrPayload,
                              version: QrVersions.auto,
                              size: qrSize,
                              backgroundColor: AppTheme.surfaceWhite,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppTheme.inkPrimary,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppTheme.inkPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    PastelCard(
                      backgroundColor: AppTheme.pastelButter,
                      hasBorder: false,
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            const Icon(
                              Icons.vpn_key_rounded,
                              size: 18,
                              color: AppTheme.inkPrimary,
                            ),
                            Text(
                              'Kode Rahasia:',
                              style: AppTheme.bodyMedium(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            Text(
                              event.secretCode,
                              style: AppTheme.bodyLarge(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Payload JSON: $qrPayload',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodySmall(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedPillButton(
                  icon: Icons.fact_check_outlined,
                  label: 'Lihat Daftar Hadir',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AttendanceListScreen(event: event),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
