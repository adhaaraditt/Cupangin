import 'package:flutter/material.dart';

abstract final class CupanginColors {
  static const Color brandBlue = Color(0xFF155EEF); 
  static const Color brandBlueDark = Color(0xFF0E45B8);
  static const Color brandBlueTint = Color(0xFFEEF4FF);
  static const Color brandNavy = Color(0xFF0B1739);
  static const Color aquaTeal = Color(0xFF0D7D7E); 
  static const Color aquaTealTint = Color(0xFFE6F6F6);

  static const Color background = Color(0xFFFFFFFF);
  static const Color pageBg = Color(0xFFF6F8FC);
  static const Color surfaceSubtle = Color(0xFFF5F6F8);
  static const Color surfaceSoft = Color(0xFFF0F2F5);
  static const Color border = Color(0xFFE6EAF0);
  static const Color borderSubtle = Color(0xFFEBF0F6);
  static const Color controlBorder = Color(0xFF838E9E);

  static const Color promoBlueStart = Color(0xFF225CE8);
  static const Color promoBlueEnd = Color(0xFF1249C9);
  static const Color promoOnBlueMuted = Color(0xFFEAF1FF);
  static const Color promoYellow = Color(0xFFFCE844);
  static const Color stockOrange = Color(0xFFB04E0F);
  static const Color heartRed = Color(0xFFE53935);

  static const Color obsidian = Color(0xFF14161B);
  static const Color obsidianElevated = Color(0xFF232730);
  static const Color obsidianBorder = Color(0xFF2E3340);

    static const Color textPrimary = Color(0xFF111318);
  static const Color textSecondary = Color(0xFF5A6270);
  static const Color textMuted = Color(0xFF666F7D);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xFFB8C0CE);

  static const Color starGold = Color(0xFFF4A623);
  static const Color badgeRed = Color(0xFFE53935);
  static const Color destructive = Color(0xFFD92D20);
  static const Color destructiveTint = Color(0xFFFEE4E2);
}

abstract final class CupanginRadius {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

abstract final class CupanginSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double bottomNavClearance = 112;
}

abstract final class CupanginTheme {
  static const String displayFontFamily = 'Mattone';

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: CupanginColors.brandBlue,
      onPrimary: Colors.white,
      secondary: CupanginColors.aquaTeal,
      onSecondary: Colors.white,
      error: CupanginColors.destructive,
      onError: Colors.white,
      surface: CupanginColors.background,
      onSurface: CupanginColors.textPrimary,
      surfaceContainerHighest: CupanginColors.surfaceSubtle,
      outline: CupanginColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CupanginColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: CupanginColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: CupanginColors.textPrimary),
        titleTextStyle: TextStyle(
          fontFamily: displayFontFamily,
          color: CupanginColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 20,
          letterSpacing: -0.4,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: displayFontFamily,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: CupanginColors.textPrimary,
          height: 1.15,
        ),
        headlineMedium: TextStyle(
          fontFamily: displayFontFamily,
          fontSize: 23,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: CupanginColors.textPrimary,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          fontFamily: displayFontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: CupanginColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: CupanginColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: CupanginColors.textPrimary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: CupanginColors.textSecondary,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: CupanginColors.textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CupanginColors.brandBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CupanginColors.textPrimary,
          minimumSize: const Size(48, 52),
          side: const BorderSide(
            color: CupanginColors.controlBorder,
            width: 1.2,
          ),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CupanginColors.surfaceSubtle,
        hintStyle: const TextStyle(
          color: CupanginColors.textMuted,
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CupanginRadius.md),
          borderSide: const BorderSide(color: CupanginColors.controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CupanginRadius.md),
          borderSide: const BorderSide(color: CupanginColors.controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CupanginRadius.md),
          borderSide: const BorderSide(color: CupanginColors.brandBlue, width: 1.8),
        ),
      ),
    );
  }
}

String formatRupiah(int price) {
  final str = price.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    final posFromEnd = str.length - i;
    buffer.write(str[i]);
    if (posFromEnd > 1 && posFromEnd % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'Rp $buffer';
}

String formatCompactRupiah(int price) {
  if (price >= 1000000) {
    final value = price / 1000000;
    return 'Rp ${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}jt';
  }
  if (price >= 1000) {
    final value = (price / 1000).round();
    return 'Rp ${value}rb';
  }
  return 'Rp $price';
}

double cupanginTextScale(BuildContext context) {
  return (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.2);
}

double cupanginProductCardExtent(BuildContext context) {
  final scale = cupanginTextScale(context);
  return 164 + (92 * scale);
}