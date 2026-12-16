import 'dart:ui';
import 'package:flutter/material.dart';

class FluentColors {
  static const accent = Color(0xFF0078D4);
  static const lightBg = Color(0xFFF3F3F3);
  static const darkBg = Color(0xFF202020);
  static const lightAcrylic = Color(0xE6FFFFFF);
  static const darkAcrylic = Color(0xCC2C2C2C);
  static const lightCard = Color(0xB3FFFFFF);
  static const darkCard = Color(0x803A3A3A);
  static const lightText = Color(0xFF1A1A1A);
  static const darkText = Color(0xFFFFFFFF);
  static const subtleText = Color(0x99000000);
  static const subtleTextDark = Color(0x99FFFFFF);
}

class FluentTheme {
  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? FluentColors.darkBg : FluentColors.lightBg;
    final card = isDark ? FluentColors.darkCard : FluentColors.lightCard;
    final textPrimary = isDark ? FluentColors.darkText : FluentColors.lightText;
    final textSubtle = isDark ? FluentColors.subtleTextDark : FluentColors.subtleText;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: FluentColors.accent,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: FluentColors.accent,
        onPrimary: Colors.white,
        secondary: FluentColors.accent,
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
        iconTheme: IconThemeData(color: textPrimary),
      ),
      cardTheme: CardTheme(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isDark ? const Color(0x19FFFFFF) : const Color(0x0F000000),
            width: 1,
          ),
        ),
        shadowColor: Colors.transparent,
        margin: const EdgeInsets.all(4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? FluentColors.darkAcrylic : FluentColors.lightAcrylic,
        indicatorColor: FluentColors.accent.withOpacity(0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: FluentColors.accent, size: 20);
          }
          return IconThemeData(color: textSubtle, size: 20);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? FluentColors.accent
              : textSubtle;
          return TextStyle(fontSize: 11, fontFamily: 'SegoeUI', color: color);
        }),
        elevation: 0,
        height: 64,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: FluentColors.accent,
        inactiveTrackColor: isDark ? const Color(0x33FFFFFF) : const Color(0x33000000),
        thumbColor: FluentColors.accent,
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? const Color(0x19FFFFFF) : const Color(0x0F000000),
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 32, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 24, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'SegoeUI', fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary,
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
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class AcrylicContainer extends StatelessWidget {
  final Widget child;
  final double blurSigma;
  final Color? tintColor;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;

  const AcrylicContainer({
    super.key,
    required this.child,
    this.blurSigma = 30,
    this.tintColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = tintColor ??
        (isDark ? const Color(0xCC2C2C2C) : const Color(0xE6FFFFFF));

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: borderRadius,
            border: Border.all(
              color: isDark ? const Color(0x19FFFFFF) : const Color(0x0F000000),
              width: 1,
            ),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
