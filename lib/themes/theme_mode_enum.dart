enum AppThemeMode { metro, fluent, winui3 }

extension AppThemeModeLabel on AppThemeMode {
  String get label => switch (this) {
        AppThemeMode.metro => 'Metro Modern UI',
        AppThemeMode.fluent => 'Fluent Design',
        AppThemeMode.winui3 => 'WinUI 3',
      };

  String get description => switch (this) {
        AppThemeMode.metro => 'Windows Phone 8 风格 · 纯色排版 · 零圆角',
        AppThemeMode.fluent => 'Windows 10 Mobile 风格 · Acrylic 材质 · 深度阴影',
        AppThemeMode.winui3 => 'Windows 11 风格 · Mica 背景 · 圆角卡片导航',
      };
}
