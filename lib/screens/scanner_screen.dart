import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../providers/qras_provider.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/outlined_pill_button.dart';
import '../widgets/pastel_card.dart';
import '../widgets/state_views.dart';
import 'participant_screen.dart';
import 'scan_result_screen.dart';

class ScannerScreen extends StatefulWidget {
  final bool isEmbedded;

  /// Opsional untuk pengujian widget test agar tidak memanggil platform view kamera.
  final Widget? scannerPreviewOverride;

  const ScannerScreen({
    super.key,
    this.isEmbedded = false,
    this.scannerPreviewOverride,
  });

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  MobileScannerController? _scannerController;
  bool _isProcessingScan = false;
  bool _torchEnabled = false;

  @override
  void initState() {
    super.initState();
    if (widget.scannerPreviewOverride == null) {
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
      );
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _handleRawQr(String rawValue) async {
    if (_isProcessingScan) return;

    final provider = context.read<QrasProvider>();
    final participantId = provider.selectedScannerParticipantId;

    if (participantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih nama peserta terlebih dahulu sebelum memindai!'),
        ),
      );
      return;
    }

    setState(() => _isProcessingScan = true);

    // Hentikan scanner segera setelah 1 QR terbaca agar tidak memproses ganda
    try {
      await _scannerController?.stop();
    } catch (_) {}

    if (!mounted) return;

    final result = await provider.scanQr(
      rawQr: rawValue,
      participantId: participantId,
    );

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanResultScreen(result: result),
      ),
    );

    if (!mounted) return;

    setState(() => _isProcessingScan = false);
    try {
      await _scannerController?.start();
    } catch (_) {}
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessingScan) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        await _handleRawQr(raw.trim());
        break;
      }
    }
  }

  Future<void> _showManualQrDialog() async {
    final textCtrl = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('Input Payload QR', style: AppTheme.headingMedium()),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gunakan fitur ini bila kamera tidak tersedia pada perangkat uji.',
                style: AppTheme.bodySmall(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textCtrl,
                decoration: const InputDecoration(
                  hintText: '{"id": 1, "code": "A7K2QX"}',
                ),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedPillButton(
            label: 'Batal',
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          BlackCircleButton(
            icon: Icons.qr_code_2_rounded,
            label: 'Proses',
            onPressed: () => Navigator.of(ctx).pop(textCtrl.text.trim()),
          ),
        ],
      ),
    );

    if (submitted != null && submitted.isNotEmpty) {
      await _handleRawQr(submitted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QrasProvider>();
    final participants = provider.participants;
    final selectedId = provider.selectedScannerParticipantId;
    final isCompact = Responsive.isCompact(context);
    final textScale = Responsive.textScaleOf(context);

    final body = SafeArea(
      child: ListView(
        padding: Responsive.pagePadding(
          context,
          hasFloatingNav: widget.isEmbedded,
        ),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!widget.isEmbedded)
                BlackCircleButton.whiteHeader(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).pop(),
                )
              else
                Flexible(
                  child: ClampedTextScale(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.pastelPeriwinkle,
                        borderRadius:
                            BorderRadius.circular(AppTheme.pillRadius),
                      ),
                      child: Text(
                        'Mode Peserta • Scanner',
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
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BlackCircleButton.whiteHeader(
                    icon: _torchEnabled
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    onPressed: () async {
                      try {
                        await _scannerController?.toggleTorch();
                        setState(() => _torchEnabled = !_torchEnabled);
                      } catch (_) {}
                    },
                  ),
                  const SizedBox(width: 8),
                  BlackCircleButton.whiteHeader(
                    icon: Icons.cameraswitch_rounded,
                    onPressed: () async {
                      try {
                        await _scannerController?.switchCamera();
                      } catch (_) {}
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Pindai QR\nKehadiran',
            style: AppTheme.headingXL(),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih identitas Anda dari daftar, lalu arahkan kamera ke QR kegiatan.',
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 18),
          PastelCard(
            backgroundColor: AppTheme.pastelButter,
            hasBorder: false,
            padding: EdgeInsets.all(isCompact ? 16 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.badge_rounded,
                      size: 18,
                      color: AppTheme.inkPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Langkah 1: Pilih Nama Peserta',
                        style: AppTheme.bodyMedium(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (provider.isLoading)
                  const LoadingStateView(message: 'Memuat daftar peserta...')
                else if (provider.errorMessage != null)
                  ErrorStateCard(
                    message: provider.errorMessage!,
                    onRetry: provider.loadAll,
                  )
                else if (participants.isEmpty)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final shouldStack = constraints.maxWidth < 290 ||
                          (isCompact && textScale >= 1.25);

                      final emptyText = Text(
                        'Belum ada peserta terdaftar.',
                        style: AppTheme.bodySmall(
                          color: AppTheme.inkPrimary,
                        ),
                      );
                      final manageBtn = BlackCircleButton(
                        icon: Icons.person_add_alt_1_rounded,
                        label: 'Kelola Peserta',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ParticipantScreen(),
                            ),
                          );
                        },
                      );

                      if (shouldStack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            emptyText,
                            const SizedBox(height: 10),
                            manageBtn,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: emptyText),
                          const SizedBox(width: 10),
                          Flexible(child: manageBtn),
                        ],
                      );
                    },
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.outlineThin),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: selectedId,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(20),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppTheme.inkPrimary,
                        ),
                        items: participants.map((p) {
                          return DropdownMenuItem<int>(
                            value: p.id,
                            child: Text(
                              '${p.name} • ${p.memberId}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.bodyMedium(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          provider.setSelectedScannerParticipant(val);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PastelCard(
            backgroundColor: AppTheme.surfaceWhite,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final boxSide =
                        math.min(constraints.maxWidth, 340.0).clamp(180.0, 340.0);
                    final viewfinderSide = boxSide * 0.62;

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: SizedBox(
                        height: boxSide,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (widget.scannerPreviewOverride != null)
                              widget.scannerPreviewOverride!
                            else
                              MobileScanner(
                                controller: _scannerController,
                                onDetect: _onDetect,
                                errorBuilder: (context, error) {
                                  return _CameraErrorView(
                                    error: error,
                                    onRetry: () {
                                      _scannerController?.start();
                                    },
                                  );
                                },
                              ),
                            // Bingkai bidik QR di tengah
                            Center(
                              child: SizedBox.square(
                                dimension: viewfinderSide,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: AppTheme.surfaceWhite,
                                      width: 3,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (_isProcessingScan)
                              Container(
                                color:
                                    AppTheme.inkPrimary.withValues(alpha: 0.65),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CircularProgressIndicator(
                                        color: AppTheme.surfaceWhite,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Memvalidasi QR...',
                                        style: AppTheme.bodyMedium(
                                          color: AppTheme.surfaceWhite,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final shouldStack = constraints.maxWidth < 310 ||
                        (isCompact && textScale >= 1.25);

                    final noteText = Text(
                      'Scanner otomatis berhenti setelah 1 QR terbaca.',
                      style: AppTheme.bodySmall(),
                    );
                    final manualBtn = OutlinedPillButton(
                      icon: Icons.keyboard_rounded,
                      label: 'Input Kode Manual',
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      onPressed: _showManualQrDialog,
                    );

                    if (shouldStack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          noteText,
                          const SizedBox(height: 10),
                          manualBtn,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: noteText),
                        const SizedBox(width: 10),
                        Flexible(child: manualBtn),
                      ],
                    );
                  },
                ),
              ],
            ),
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

class _CameraErrorView extends StatelessWidget {
  final MobileScannerException error;
  final VoidCallback onRetry;

  const _CameraErrorView({
    required this.error,
    required this.onRetry,
  });

  String get _errorMessage {
    switch (error.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        return 'Izin kamera ditolak. Berikan akses kamera di pengaturan perangkat Android Anda untuk memindai QR.';
      case MobileScannerErrorCode.unsupported:
        return 'Perangkat ini tidak mendukung pemindaian kamera secara langsung.';
      default:
        return 'Kamera tidak dapat diakses saat ini (${error.errorCode.name}). Pastikan izin kamera aktif.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.statusDitolakBg,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.no_photography_rounded,
                  size: 28,
                  color: AppTheme.statusDitolakText,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Akses Kamera Bermasalah',
                textAlign: TextAlign.center,
                style:
                    AppTheme.headingMedium(color: AppTheme.statusDitolakText),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: AppTheme.bodySmall(
                  color: AppTheme.statusDitolakText,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              BlackCircleButton(
                icon: Icons.refresh_rounded,
                label: 'Coba Lagi',
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
