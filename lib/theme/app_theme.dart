import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // Warna Dasar & Latar
  static const Color scaffoldBg = Color(0xFFF4F3EF);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color outlineThin = Color(0xFFE6E4DE);
  static const Color inkPrimary = Color(0xFF151515);
  static const Color textSecondary = Color(0xFF6B6A66);

  // Warna Pastel Bento
  static const Color pastelSage = Color(0xFFDDE8C9);
  static const Color pastelPeriwinkle = Color(0xFFCBD9F4);
  static const Color pastelLavender = Color(0xFFE3D9F3);
  static const Color pastelButter = Color(0xFFF6EBCB);
  static const Color pastelPeach = Color(0xFFF9DCCB);

  // Warna Tile Highlight (Lebih Jenuh / Flat)
  static const Color highlightOrange = Color(0xFFF59B5B);
  static const Color highlightBlue = Color(0xFF9DB4F0);
  static const Color highlightPurple = Color(0xFFC9A7EE);
  static const Color highlightGreen = Color(0xFF8FD1A0);
  static const Color highlightPink = Color(0xFFF2A7A7);
  static const Color highlightYellow = Color(0xFFE8DB9A);

  // Warna Status (Pill Pastel + Teks Gelap)
  static const Color statusHadirBg = Color(0xFFDDE8C9);
  static const Color statusHadirText = Color(0xFF2F5D2A);

  static const Color statusTerlambatBg = Color(0xFFF6EBCB);
  static const Color statusTerlambatText = Color(0xFF8A5A00);

  static const Color statusDitolakBg = Color(0xFFF9D6D3);
  static const Color statusDitolakText = Color(0xFFA3312B);

  static const Color statusBelumHadirBg = Color(0xFFECEBE7);
  static const Color statusBelumHadirText = Color(0xFF6B6A66);

  // Bentuk & Radius
  static const double cardRadius = 30.0;
  static const double innerRadius = 22.0;
  static const double pillRadius = 999.0;

  // Palet rotasi untuk kartu/avatar
  static const List<Color> pastelPalette = [
    pastelSage,
    pastelPeriwinkle,
    pastelLavender,
    pastelButter,
    pastelPeach,
  ];

  static const List<Color> highlightPalette = [
    highlightOrange,
    highlightBlue,
    highlightPurple,
    highlightGreen,
    highlightPink,
    highlightYellow,
  ];

  // Tipografi Outfit (Judul & Statistik)
  static TextStyle headingXL({
    Color color = inkPrimary,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.outfit(
      fontSize: 34,
      height: 1.15,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -0.6,
    );
  }

  static TextStyle headingLarge({
    Color color = inkPrimary,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.outfit(
      fontSize: 26,
      height: 1.2,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -0.4,
    );
  }

  static TextStyle headingMedium({
    Color color = inkPrimary,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.outfit(
      fontSize: 20,
      height: 1.25,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle statNumber({
    Color color = inkPrimary,
    double fontSize = 36,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      height: 1.05,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: -1.0,
    );
  }

  // Tipografi DM Sans (Teks Isi & Label)
  static TextStyle bodyLarge({
    Color color = inkPrimary,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return GoogleFonts.dmSans(
      fontSize: 16,
      height: 1.4,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle bodyMedium({
    Color color = inkPrimary,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.dmSans(
      fontSize: 14,
      height: 1.4,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle bodySmall({
    Color color = textSecondary,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return GoogleFonts.dmSans(
      fontSize: 12,
      height: 1.35,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.dmSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: const ColorScheme.light(
        primary: inkPrimary,
        onPrimary: surfaceWhite,
        secondary: highlightOrange,
        onSecondary: inkPrimary,
        surface: surfaceWhite,
        onSurface: inkPrimary,
        error: statusDitolakText,
        onError: surfaceWhite,
        outline: outlineThin,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: headingXL(fontWeight: FontWeight.w700),
        displayMedium: headingXL(),
        headlineLarge: headingLarge(),
        headlineMedium: headingMedium(),
        titleLarge: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: inkPrimary,
        ),
        titleMedium: bodyLarge(fontWeight: FontWeight.w600),
        bodyLarge: bodyLarge(),
        bodyMedium: bodyMedium(),
        bodySmall: bodySmall(),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: headingMedium(),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: outlineThin, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: outlineThin,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        hintStyle: bodyMedium(color: textSecondary),
        labelStyle: bodyMedium(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: outlineThin, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: outlineThin, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: inkPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: statusDitolakText, width: 1.2),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: inkPrimary,
        foregroundColor: surfaceWhite,
        elevation: 0,
        shape: StadiumBorder(),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: inkPrimary,
        contentTextStyle: bodyMedium(color: surfaceWhite),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
