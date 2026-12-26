import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../themes/theme_provider.dart';
import '../themes/theme_mode_enum.dart';
import '../features/library/library_screen.dart';
import '../core/audio/metadata_parser.dart';
import '../core/services/cover_service.dart';
import '../core/services/blacklist_service.dart';
import '../themes/metro/screens/metro_library.dart';
import '../themes/fluent/screens/fluent_library.dart';
import '../themes/winui3/screens/winui3_library.dart';

class AlbumPlayerApp extends ConsumerWidget {
  const AlbumPlayerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    return MaterialApp(
      title: 'Albumify',
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      theme: ThemeFactory.build(themeMode, Brightness.light),
      darkTheme: ThemeFactory.build(themeMode, Brightness.dark),
      themeMode: ThemeMode.system,
      home: const MainShell(),
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});
  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  void initState() {
    super.initState();
    _scanMusic();
  }

  Future<void> _scanMusic() async {
    final granted = await Permission.audio.request().isGranted ||
        await Permission.storage.request().isGranted;
    if (!granted) return;
    ref.read(scanningProvider.notifier).state = true;
    try {
      ref.read(coverServiceProvider).clearMemoryCache();
      final blacklist = ref.read(blacklistProvider).blockedIds;
      final albums = await MusicScanner.scanLibrary(blacklist: blacklist);
      ref.read(albumsProvider.notifier).state = albums;
    } catch (e) {
      debugPrint('扫描失败: $e');
    }
    ref.read(scanningProvider.notifier).state = false;
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    switch (themeMode) {
      case AppThemeMode.metro:
        return const MetroLibraryScreen();
      case AppThemeMode.fluent:
        return const FluentLibraryScreen();
      case AppThemeMode.winui3:
        return const WinUI3LibraryScreen();
    }
  }
}
