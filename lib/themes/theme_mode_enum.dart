enum AppThemeMode { metro, fluent, winui3 }

extension AppThemeModeLabel on AppThemeMode {
  String get label => switch (this) {
        AppThemeMode.metro => 'Metro Modern UI',
        AppThemeMode.fluent => 'Fluent Design System',
        AppThemeMode.winui3 => 'WinUI 3',
      };

  String get description => switch (this) {
        AppThemeMode.metro => 'Content-first typography with bold color accents and flat tiles',
        AppThemeMode.fluent => 'Depth, material effects with acrylic and reveal highlights',
        AppThemeMode.winui3 => 'Modern Windows consistency with rounded cards and navigation view',
      };
}
