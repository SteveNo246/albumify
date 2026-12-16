import 'package:flutter/material.dart';

class MetroColors {
  static const accent = Color(0xFF0078D7);
  static const lightBg = Color(0xFFFFFFFF);
  static const darkBg = Color(0xFF1D1D1D);
  static const lightSurface = Color(0xFFF0F0F0);
  static const darkSurface = Color(0xFF2D2D2D);
  static const lightText = Color(0xFF1A1A1A);
  static const darkText = Color(0xFFFFFFFF);
  static const tileColors = [
    Color(0xFF0078D7),
    Color(0xFFE81123),
    Color(0xFF00CC6A),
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
        backgroundColor: bg,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 24,
          fontWeight: FontWeight.w300,
          color: textPrimary,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        margin: EdgeInsets.zero,
      ),
      listTileTheme: ListTileThemeData(
        textColor: textPrimary,
        iconColor: textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
        inactiveTrackColor: surface,
        thumbColor: MetroColors.accent,
        trackHeight: 3,
      ),
      dividerTheme: DividerThemeData(
        color: surface,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 42,
          fontWeight: FontWeight.w300,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 28,
          fontWeight: FontWeight.w300,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: textPrimary,
        ),
        labelSmall: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textPrimary.withOpacity(0.7),
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
