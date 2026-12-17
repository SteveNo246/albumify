# Album Player

**[中文文档](README.zh-CN.md)**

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
├── main.dart                              # Entry point
├── app/app.dart                           # MaterialApp + theme-aware routing
├── core/
│   ├── audio/
│   │   ├── audio_engine.dart              # Playback controller (just_audio)
│   │   └── metadata_parser.dart           # MediaStore scanning + artwork
│   └── models/
│       ├── album.dart                     # Album model with sortedTracks
│       └── track.dart                     # Track model
├── features/
│   ├── library/library_screen.dart        # Shared album detail + track list
│   ├── player/now_playing_screen.dart     # Shared now playing UI
│   ├── search/search_screen.dart          # Search page
│   └── settings/settings_screen.dart      # Settings + theme switcher
├── themes/
│   ├── theme_provider.dart                # Theme state + persistence
│   ├── theme_mode_enum.dart               # AppThemeMode enum
│   ├── metro/
│   │   ├── metro_theme.dart               # Metro theme data
│   │   └── screens/                       # WP8-style dedicated screens
│   ├── fluent/
│   │   ├── fluent_theme.dart              # Fluent theme + AcrylicContainer
│   │   └── screens/                       # W10M-style dedicated screens
│   └── winui3/
│       ├── winui3_theme.dart              # WinUI3 theme data
│       └── screens/                       # Win11-style dedicated screens
└── shared/                                # Shared widgets
```

## Three Design Systems

### Metro Modern UI (Windows Phone 8)
Pivot horizontal swipe tabs (Albums / Artists / Songs / Playlists). Full-screen black Now Playing with album art taking 70% of screen. Zero border-radius, Segoe WP Light large typography, flat line icons.

### Fluent Design System (Windows 10 Mobile)
Hamburger menu DrawerLayout with swipe-from-left gesture. Acrylic translucent backgrounds, 8px rounded corners, Reveal Highlight effects, depth shadows.

### WinUI 3 (Windows 11)
NavigationView left sidebar (expanded on wide screens, collapsed to bottom nav on narrow). Grid/list dual-view toggle. Mica base color, 4px rounded cards, thin borders, Segoe UI Variable compact typography.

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
- `audio_service` / `audio_session` — MIT
- `on_audio_query` — MIT
- `flutter_riverpod` — MIT
- `permission_handler` — MIT
- `shared_preferences` / `path_provider` / `path` — BSD

## License

MIT License — see [LICENSE](LICENSE) file for details.
