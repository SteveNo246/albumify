import 'package:flutter/material.dart';

class MetroColors {
  static const accent = Color(0xFF0082C0);
  static const appBarBg = Color(0xFF212021);
  static const lightBg = Color(0xFFFFFFFF);
  static const darkBg = Color(0xFF000000);
  static const lightSurface = Color(0xFFF0F0F0);
  static const darkSurface = Color(0xFF1F1F1F);
  static const lightText = Color(0xFF000000);
  static const darkText = Color(0xFFFFFFFF);
  static const disabledColor = Color(0x66FFFFFF);
  static const progressBarBg = Color(0x19FFFFFF);
  static const tileColors = [
    Color(0xFF0082C0),
    Color(0xFFE81123),
    Color(0xFF107C10),
    Color(0xFFFFB900),
    Color(0xFF886AB5),
    Color(0xFFE3008C),
    Color(0xFF00B7C3),
    Color(0xFFCA5010),
  ];
}

class MetroTheme {
  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? MetroColors.darkBg : MetroColors.lightBg;
    final surface = isDark ? MetroColors.darkSurface : MetroColors.lightSurface;
    final textPrimary = isDark ? MetroColors.darkText : MetroColors.lightText;

    return ThemeData(
      useMaterial3: false,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: MetroColors.accent,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: MetroColors.accent,
        onPrimary: Colors.white,
        secondary: MetroColors.accent,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: textPrimary,
        error: const Color(0xFFE81123),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MetroColors.appBarBg,
        elevation: 0,
        titleTextStyle: const TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 25,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        margin: EdgeInsets.zero,
      ),
      listTileTheme: ListTileThemeData(
        textColor: textPrimary,
        iconColor: textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg,
        selectedItemColor: MetroColors.accent,
        unselectedItemColor: textPrimary.withOpacity(0.6),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: MetroColors.accent,
        inactiveTrackColor: isDark ? MetroColors.progressBarBg : surface,
        thumbColor: MetroColors.accent,
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 0),
      ),
      dividerTheme: DividerThemeData(
        color: surface,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 58,
          fontWeight: FontWeight.w300,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 40,
          fontWeight: FontWeight.w300,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 28,
          fontWeight: FontWeight.w300,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 20,
          fontWeight: FontWeight.w400,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 20,
          fontWeight: FontWeight.w400,
          color: textPrimary,
        ),
        labelSmall: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimary.withOpacity(0.7),
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
