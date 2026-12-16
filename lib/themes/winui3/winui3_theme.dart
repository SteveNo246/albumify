import 'package:flutter/material.dart';

class WinUI3Colors {
  static const accent = Color(0xFF0067C0);
  static const lightBg = Color(0xFFF9F9F9);
  static const darkBg = Color(0xFF202020);
  static const lightCard = Color(0xFFFFFFFF);
  static const darkCard = Color(0xFF2D2D2D);
  static const lightNav = Color(0xFFF3F3F3);
  static const darkNav = Color(0xFF272727);
  static const lightText = Color(0xFF1A1A1A);
  static const darkText = Color(0xFFFFFFFF);
  static const subtleText = Color(0x88000000);
  static const subtleTextDark = Color(0x88FFFFFF);
  static const dividerLight = Color(0x14000000);
  static const dividerDark = Color(0x14FFFFFF);
}

class WinUI3Theme {
  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? WinUI3Colors.darkBg : WinUI3Colors.lightBg;
    final card = isDark ? WinUI3Colors.darkCard : WinUI3Colors.lightCard;
    final nav = isDark ? WinUI3Colors.darkNav : WinUI3Colors.lightNav;
    final textPrimary = isDark ? WinUI3Colors.darkText : WinUI3Colors.lightText;
    final textSubtle = isDark ? WinUI3Colors.subtleTextDark : WinUI3Colors.subtleText;
    final divider = isDark ? WinUI3Colors.dividerDark : WinUI3Colors.dividerLight;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: WinUI3Colors.accent,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: WinUI3Colors.accent,
        onPrimary: Colors.white,
        secondary: WinUI3Colors.accent,
        onSecondary: Colors.white,
        surface: card,
        onSurface: textPrimary,
        error: const Color(0xFFC42B1C),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'SegoeUI',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        iconTheme: IconThemeData(color: textPrimary, size: 18),
      ),
      cardTheme: CardTheme(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: divider, width: 1),
        ),
        shadowColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: nav,
        indicatorColor: WinUI3Colors.accent.withOpacity(0.12),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: WinUI3Colors.accent, size: 18);
          }
          return IconThemeData(color: textSubtle, size: 18);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? WinUI3Colors.accent
              : textSubtle;
          return TextStyle(fontSize: 11, fontFamily: 'SegoeUI', color: color);
        }),
        elevation: 0,
        height: 56,
        surfaceTintColor: Colors.transparent,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: WinUI3Colors.accent,
        inactiveTrackColor: divider,
        thumbColor: WinUI3Colors.accent,
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF373737) : const Color(0xFFEBEBEB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: WinUI3Colors.accent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        hintStyle: TextStyle(color: textSubtle, fontSize: 13),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 28, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 22, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w400, color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 12, fontWeight: FontWeight.w400, color: textSubtle,
        ),
        labelSmall: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 10, fontWeight: FontWeight.w600, color: textSubtle,
        ),
      ),
    );
  }
}
