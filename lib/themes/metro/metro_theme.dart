import 'package:flutter/material.dart';

/// Metro Modern UI — 参照 Windows Phone 8 自带音乐播放器 (Xbox Music)
/// 特征：纯黑/白背景、Segoe WP Light 超大标题、无圆角、色块强调、Pivot 导航感
class MetroTheme {
  static const _accent = Color(0xFF0078D7);
  static const _tileColors = [
    Color(0xFF0078D7), Color(0xFFE81123), Color(0xFF00CC6A),
    Color(0xFFFFB900), Color(0xFF886AB5), Color(0xFFE3008C),
  ];

  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final fg = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF1A1A1A);
    final sub = isDark ? const Color(0xAAFFFFFF) : const Color(0x88000000);

    return ThemeData(
      useMaterial3: false,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: _accent,
      colorScheme: ColorScheme(
        brightness: brightness, primary: _accent, onPrimary: Colors.white,
        secondary: _accent, onSecondary: Colors.white,
        surface: isDark ? const Color(0xFF1D1D1D) : const Color(0xFFF0F0F0),
        onSurface: fg, error: const Color(0xFFE81123), onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg, elevation: 0, scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontFamily: 'SegoeUI', fontSize: 28,
          fontWeight: FontWeight.w300, color: fg, letterSpacing: -0.5),
        iconTheme: IconThemeData(color: fg, size: 22),
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF1D1D1D) : const Color(0xFFF5F5F5),
        elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg, selectedItemColor: _accent,
        unselectedItemColor: sub, type: BottomNavigationBarType.fixed, elevation: 0,
        selectedLabelStyle: const TextStyle(fontFamily: 'SegoeUI', fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontFamily: 'SegoeUI', fontSize: 11),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: _accent, inactiveTrackColor: isDark ? const Color(0xFF333333) : const Color(0xFFDDDDDD),
        thumbColor: _accent, trackHeight: 2,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      dividerTheme: DividerThemeData(color: isDark ? const Color(0xFF333333) : const Color(0xFFE0E0E0), thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _accent, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          textStyle: const TextStyle(fontFamily: 'SegoeUI', fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg, side: BorderSide(color: fg),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: isDark ? const Color(0xFF1D1D1D) : const Color(0xFFF0F0F0),
        border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero,
          borderSide: const BorderSide(color: _accent, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintStyle: TextStyle(color: sub, fontFamily: 'SegoeUI'),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 42, fontWeight: FontWeight.w300, color: fg),
        headlineMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 28, fontWeight: FontWeight.w300, color: fg),
        titleLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 20, fontWeight: FontWeight.w600, color: fg),
        titleMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 15, fontWeight: FontWeight.w600, color: fg),
        bodyLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w400, color: fg),
        bodyMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 12, fontWeight: FontWeight.w400, color: sub),
        labelSmall: TextStyle(fontFamily: 'SegoeUI', fontSize: 10, fontWeight: FontWeight.w600, color: sub, letterSpacing: 1.5),
      ),
    );
  }
}
