# Album Player

A cross-platform album music player with three Microsoft design system themes: **Metro Modern UI**, **Fluent Design System**, and **WinUI 3**.

## Features

- **Three UI Themes** — Switch freely between Metro, Fluent, and WinUI 3 in Settings
- **Album Playback Mode** — Automatically reads track numbers from metadata and plays in order
- **Full Format Support** — MP3, FLAC, AAC, WAV, OGG, OPUS, WMA, ALAC, APE (via just_audio + FFmpeg)
- **Background Playback** — Notification controls, lock screen media controls
- **Search** — Search across tracks, artists, and albums
- **Responsive Layout** — Adapts to phones, tablets, and foldables
- **Cross-Platform Ready** — Built with Flutter for easy iOS/Desktop expansion

## Requirements

- Flutter SDK >= 3.24.0
- Dart SDK >= 3.5.0
- Android SDK (minSdk 24 / Android 7.0+)

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run on connected device/emulator
flutter run

# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release

# Build App Bundle (for Google Play)
flutter build appbundle --release
```

APK output: `build/app/outputs/flutter-apk/app-debug.apk`

## Project Structure

```
lib/
├── main.dart                          # Entry point
├── app/app.dart                       # MaterialApp + navigation shell
├── core/
│   ├── audio/
│   │   ├── audio_engine.dart          # Playback controller (just_audio)
│   │   └── metadata_parser.dart       # File scanning + tag parsing
│   ├── models/
│   │   ├── album.dart                 # Album model with sortedTracks
│   │   └── track.dart                 # Track model
│   └── db/                            # Local database (drift, future)
├── features/
│   ├── library/library_screen.dart    # Album grid + detail view
│   ├── player/now_playing_screen.dart # Full playback UI
│   ├── search/search_screen.dart      # Search across library
│   └── settings/settings_screen.dart  # Theme switcher + about
├── themes/
│   ├── theme_provider.dart            # Theme state + persistence
│   ├── theme_mode_enum.dart           # AppThemeMode enum
│   ├── metro/metro_theme.dart         # Metro Modern UI theme
│   ├── fluent/fluent_theme.dart       # Fluent Design + Acrylic widget
│   └── winui3/winui3_theme.dart       # WinUI 3 theme
└── shared/                            # Shared widgets
```

## Three Design Systems

### Metro Modern UI
Content-first typography with bold color accents, flat tiles, and Pivot-style navigation. Inspired by Windows Phone / Windows 8 design language.

### Fluent Design System
Depth and material effects with acrylic blur backgrounds, reveal highlights, and layered surfaces. The modern Windows 10/11 aesthetic.

### WinUI 3
Modern Windows consistency with rounded cards, NavigationView patterns, and Segoe UI Variable typography. The latest Windows app design standard.

Switch between them anytime in **Settings → Appearance**.

## Architecture Decisions

| Decision | Rationale |
|----------|-----------|
| Flutter over React Native | Skia rendering enables pixel-perfect custom themes; better cross-platform story |
| From scratch (no fork) | GPL/AGPL licensed players restrict reuse; existing UIs are all Material Design |
| just_audio + audio_service | MIT licensed, mature, gapless playback, background service built-in |
| Riverpod for state management | Compile-safe, testable, minimal boilerplate |
| minSdk 24 | Covers 99%+ active devices; Flutter 3.38 requirement |

## Original Work Notice

This project is **original work**, built from scratch without forking any existing open-source project. All code was written specifically for this project. No third-party code has been copied or derived from any existing music player application.

Third-party dependencies used (all permissively licensed):
- `just_audio` — MIT
- `audio_service` — MIT
- `audio_session` — MIT
- `flutter_riverpod` — MIT
- `shared_preferences` — BSD
- `path_provider` — BSD
- `path` — BSD

## License

MIT License — see [LICENSE](LICENSE) file for details.
