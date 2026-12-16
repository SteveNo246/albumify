import 'dart:ui';
import 'package:flutter/material.dart';

/// Fluent Design System — 参照 Windows 10 Mobile Groove Music 播放器
/// 特征：Acrylic 半透明背景、Reveal Highlight、圆角 8px、深度阴影、Segoe UI Variable
class FluentTheme {
  static const _accent = Color(0xFF0078D4);

  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF202020) : const Color(0xFFF3F3F3);
    final card = isDark ? const Color(0x803A3A3A) : const Color(0xB3FFFFFF);
    final fg = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF1A1A1A);
    final sub = isDark ? const Color(0x99FFFFFF) : const Color(0x99000000);
    final border = isDark ? const Color(0x19FFFFFF) : const Color(0x0F000000);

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
        iconTheme: IconThemeData(color: fg),
      ),
      cardTheme: CardThemeData(
        color: card, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: border)),
        shadowColor: Colors.transparent, margin: const EdgeInsets.all(4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xCC2C2C2C) : const Color(0xE6FFFFFF),
        indicatorColor: _accent.withOpacity(0.15),
        iconTheme: WidgetStateProperty.resolveWith((s) =>
          IconThemeData(color: s.contains(WidgetState.selected) ? _accent : sub, size: 20)),
        labelTextStyle: WidgetStateProperty.resolveWith((s) =>
          TextStyle(fontSize: 11, fontFamily: 'SegoeUI',
            color: s.contains(WidgetState.selected) ? _accent : sub)),
        elevation: 0, height: 64, surfaceTintColor: Colors.transparent,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? const Color(0xCC2C2C2C) : const Color(0xE6FFFFFF),
        selectedIconTheme: const IconThemeData(color: _accent, size: 20),
        unselectedIconTheme: IconThemeData(color: sub, size: 20),
        selectedLabelTextStyle: const TextStyle(fontFamily: 'SegoeUI', fontSize: 11, color: _accent),
        unselectedLabelTextStyle: TextStyle(fontFamily: 'SegoeUI', fontSize: 11, color: sub),
        indicatorColor: _accent.withOpacity(0.15),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: _accent,
        inactiveTrackColor: isDark ? const Color(0x33FFFFFF) : const Color(0x33000000),
        thumbColor: _accent, trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _accent, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg, side: BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: isDark ? const Color(0xFF373737) : const Color(0xEBEBEBFF),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _accent, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        hintStyle: TextStyle(color: sub, fontSize: 13),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 32, fontWeight: FontWeight.w600, color: fg),
        headlineMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 24, fontWeight: FontWeight.w600, color: fg),
        titleLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 18, fontWeight: FontWeight.w600, color: fg),
        titleMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w600, color: fg),
        bodyLarge: TextStyle(fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w400, color: fg),
        bodyMedium: TextStyle(fontFamily: 'SegoeUI', fontSize: 12, fontWeight: FontWeight.w400, color: sub),
        labelSmall: TextStyle(fontFamily: 'SegoeUI', fontSize: 10, fontWeight: FontWeight.w600, color: sub, letterSpacing: 0.5),
      ),
    );
  }
}

class AcrylicContainer extends StatelessWidget {
  final Widget child;
  final double blurSigma;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;

  const AcrylicContainer({super.key, required this.child, this.blurSigma = 30,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)), this.padding});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xCC2C2C2C) : const Color(0xE6FFFFFF),
            borderRadius: borderRadius,
            border: Border.all(color: isDark ? const Color(0x19FFFFFF) : const Color(0x0F000000)),
          ),
          padding: padding, child: child,
        ),
      ),
    );
  }
}
