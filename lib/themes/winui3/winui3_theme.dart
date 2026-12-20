import 'package:flutter/material.dart';

/// WinUI 3 — 参照 Windows 11 Groove Music / 新版媒体播放器
/// 特征：Mica 背景色、4px 圆角卡片、NavigationView 侧栏风格、Segoe UI Variable、细边框
class WinUI3Theme {
  static const _accent = Color(0xFF0067C0);

  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    // Mica-like base colors
    final bg = isDark ? const Color(0xFF202020) : const Color(0xFFF3F3F3);
    final card = isDark ? const Color(0xFF2D2D2D) : const Color(0xFFFFFFFF);
    final nav = isDark ? const Color(0xFF272727) : const Color(0xFFF3F3F3);
    final fg = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF1A1A1A);
    final sub = isDark ? const Color(0x88FFFFFF) : const Color(0x88000000);
    final border = isDark ? const Color(0x14FFFFFF) : const Color(0x14000000);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: _accent,
      colorScheme: ColorScheme(
        brightness: brightness, primary: _accent, onPrimary: Colors.white,
        secondary: _accent, onSecondary: Colors.white,
        surface: card, onSurface: fg,
        error: const Color(0xFFC42B1C), onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontFamily: 'SegoeUI', fontSize: 20, fontWeight: FontWeight.w600, color: fg),
        iconTheme: IconThemeData(color: fg, size: 20),
      ),
      cardTheme: CardThemeData(
        color: card, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: BorderSide(color: border)),
        shadowColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: nav, indicatorColor: _accent.withOpacity(0.12),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        iconTheme: WidgetStateProperty.resolveWith((s) =>
          IconThemeData(color: s.contains(WidgetState.selected) ? _accent : sub, size: 18)),
        labelTextStyle: WidgetStateProperty.resolveWith((s) =>
          TextStyle(fontSize: 11, fontFamily: 'SegoeUI',
            color: s.contains(WidgetState.selected) ? _accent : sub)),
        elevation: 0, height: 56, surfaceTintColor: Colors.transparent,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: nav,
        selectedIconTheme: const IconThemeData(color: _accent, size: 18),
        unselectedIconTheme: IconThemeData(color: sub, size: 18),
        selectedLabelTextStyle: const TextStyle(fontFamily: 'SegoeUI', fontSize: 11, color: _accent),
        unselectedLabelTextStyle: TextStyle(fontFamily: 'SegoeUI', fontSize: 11, color: sub),
        indicatorColor: _accent.withOpacity(0.12),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: _accent, inactiveTrackColor: border,
        thumbColor: _accent, trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _accent, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg, side: BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: isDark ? const Color(0xFF373737) : const Color(0xFFEBEBEB),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: _accent, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        hintStyle: TextStyle(color: sub, fontSize: 13),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 32, fontWeight: FontWeight.w600, color: fg),
        headlineMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 28, fontWeight: FontWeight.w600, color: fg),
        titleLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 20, fontWeight: FontWeight.w600, color: fg),
        titleMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 16, fontWeight: FontWeight.w600, color: fg),
        bodyLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w400, color: fg),
        bodyMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 12, fontWeight: FontWeight.w600, color: sub),
        labelSmall: TextStyle(fontFamily: 'SegoeUI', fontSize: 12, fontWeight: FontWeight.w400, color: sub),
      ),
    );
  }
}
