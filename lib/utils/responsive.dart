import 'dart:math' as math;
import 'package:flutter/material.dart';

enum ScreenSizeType {
  compact, // < 360 dp
  medium, // 360 .. < 600 dp
  expanded, // >= 600 dp
}

class Responsive {
  Responsive._();

  static const double compactBreakpoint = 360.0;
  static const double expandedBreakpoint = 600.0;
  static const double maxContentWidth = 600.0;

  static double width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double widthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static double textScaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1.0);

  static ScreenSizeType sizeType(BuildContext context) {
    final w = width(context);
    if (w < compactBreakpoint) return ScreenSizeType.compact;
    if (w < expandedBreakpoint) return ScreenSizeType.medium;
    return ScreenSizeType.expanded;
  }

  static bool isCompact(BuildContext context) =>
      width(context) < compactBreakpoint;

  static bool isMedium(BuildContext context) {
    final w = width(context);
    return w >= compactBreakpoint && w < expandedBreakpoint;
  }

  static bool isExpanded(BuildContext context) =>
      width(context) >= expandedBreakpoint;

  static double horizontalPadding(BuildContext context) =>
      isCompact(context) ? 14.0 : 20.0;

  static double cardPadding(BuildContext context) =>
      isCompact(context) ? 16.0 : 20.0;

  /// Menghitung EdgeInsets halaman yang otomatis memusatkan konten dengan lebar
  /// maksimum sekitar 600 dp pada tablet/layar lebar (>= 600 dp) serta memberi
  /// ruang bawah yang aman terhadap floating bottom nav dan gesture bar.
  static EdgeInsets pagePadding(
    BuildContext context, {
    bool hasFloatingNav = false,
    double top = 16.0,
  }) {
    final screenW = width(context);
    final baseHPad = horizontalPadding(context);
    final extraHPad = math.max(0.0, (screenW - maxContentWidth) / 2.0);
    final effectiveHPad = math.max(baseHPad, extraHPad);
    final bottomPad = hasFloatingNav ? 116.0 : 32.0;
    return EdgeInsets.fromLTRB(effectiveHPad, top, effectiveHPad, bottomPad);
  }

  /// Menghitung ukuran QR persegi: min(lebar layar - padding, 320).
  static double qrSizeForWidth(double availableWidth, {double padding = 32.0}) {
    return math.min(math.max(availableWidth - padding, 120.0), 320.0);
  }

  static double qrSideLength({
    required double availableWidth,
    required double screenWidth,
    double screenHorizontalPadding = 96.0,
  }) {
    final byScreen = screenWidth - screenHorizontalPadding;
    final candidate = math.min(availableWidth, byScreen);
    return candidate.clamp(120.0, 320.0);
  }
}

/// Membatasi lebar konten maksimum sekitar 600 dp dan memosisikannya di tengah
/// pada layar tablet / lebar (>= 600 dp).
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = Responsive.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Membatasi textScaler maksimum (default 1.3x) pada komponen UI yang sempit
/// (seperti bottom nav, pill button, date strip, dan ring gauge) agar tidak overflow
/// saat font scale sistem diatur hingga 1.5x.
class ClampedTextScale extends StatelessWidget {
  final Widget child;
  final double maxScale;

  const ClampedTextScale({
    super.key,
    required this.child,
    this.maxScale = 1.3,
  });

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxScale,
      child: child,
    );
  }
}

/// Menyusun dua tombol aksi secara horizontal (Row + Expanded) bila ruang cukup,
/// atau menyusunnya secara vertikal bila lebar sempit / font scale besar.
class ResponsiveActionRow extends StatelessWidget {
  final Widget first;
  final Widget second;
  final int firstFlex;
  final int secondFlex;
  final double spacing;
  final double stackThreshold;

  const ResponsiveActionRow({
    super.key,
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
    this.spacing = 10,
    this.stackThreshold = 275,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = Responsive.textScaleOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveThreshold =
            textScale > 1.3 ? stackThreshold + 35 : stackThreshold;
        final shouldStack = constraints.maxWidth < effectiveThreshold;

        if (shouldStack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              SizedBox(height: spacing),
              second,
            ],
          );
        }

        return Row(
          children: [
            Expanded(flex: firstFlex, child: first),
            SizedBox(width: spacing),
            Expanded(flex: secondFlex, child: second),
          ],
        );
      },
    );
  }
}

typedef AdaptiveActionRow = ResponsiveActionRow;
