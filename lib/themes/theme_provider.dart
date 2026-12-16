import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_mode_enum.dart';
import 'metro/metro_theme.dart';
import 'fluent/fluent_theme.dart';
import 'winui3/winui3_theme.dart';

final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<AppThemeMode> {
  static const _key = 'app_theme_mode';

  ThemeNotifier() : super(AppThemeMode.fluent) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value != null) {
      state = AppThemeMode.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AppThemeMode.fluent,
      );
    }
  }

  Future<void> setTheme(AppThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

class ThemeFactory {
  static ThemeData build(AppThemeMode mode, Brightness brightness) {
    return switch (mode) {
      AppThemeMode.metro => MetroTheme.build(brightness),
      AppThemeMode.fluent => FluentTheme.build(brightness),
      AppThemeMode.winui3 => WinUI3Theme.build(brightness),
    };
  }
}
