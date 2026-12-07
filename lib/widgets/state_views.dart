import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'black_circle_button.dart';
import 'pastel_card.dart';

/// Tampilan saat aplikasi sedang memuat data dari database SQLite.
class LoadingStateView extends StatelessWidget {
  final String message;

  const LoadingStateView({
    super.key,
    this.message = 'Memuat data dari perangkat...',
  });

  @override
  Widget build(BuildContext context) {
    return PastelCard(
      backgroundColor: AppTheme.surfaceWhite,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3.2,
              color: AppTheme.inkPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Tampilan error saat gagal membaca/memproses database, dilengkapi tombol Coba lagi.
class ErrorStateCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return PastelCard(
      backgroundColor: AppTheme.statusDitolakBg,
      hasBorder: false,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: AppTheme.surfaceWhite,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 34,
              color: AppTheme.statusDitolakText,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Terjadi Kesalahan',
            textAlign: TextAlign.center,
            style: AppTheme.headingMedium(color: AppTheme.statusDitolakText),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTheme.bodySmall(
              color: AppTheme.statusDitolakText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          BlackCircleButton(
            icon: Icons.refresh_rounded,
            label: 'Coba Lagi',
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
