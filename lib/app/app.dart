import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../themes/theme_provider.dart';
import '../themes/theme_mode_enum.dart';
import '../features/library/library_screen.dart';
import '../features/player/now_playing_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/search/search_screen.dart';
import '../core/audio/metadata_parser.dart';
import 'package:permission_handler/permission_handler.dart';
import '../themes/metro/screens/metro_library.dart';
import '../themes/metro/screens/metro_now_playing.dart';
import '../themes/fluent/screens/fluent_library.dart';
import '../themes/winui3/screens/winui3_library.dart';

class AlbumPlayerApp extends ConsumerWidget {
  const AlbumPlayerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: '专辑播放器',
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
  int _currentIndex = 0;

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
      albumArtCache.clear();
      final albums = await MusicScanner.scanLibrary();
      ref.read(albumsProvider.notifier).state = albums;
      for (final album in albums.take(20)) {
        if (!albumArtCache.containsKey(album.id)) {
          final art = await MusicScanner.getAlbumArtByFirstSong(album.id);
          albumArtCache[album.id] = art;
        }
      }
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
        return _buildMetroShell();
      case AppThemeMode.fluent:
        return _buildFluentShell();
      case AppThemeMode.winui3:
        return _buildWinUI3Shell();
    }
  }

  /// Metro: Each page is a full Scaffold. Bottom nav wraps all.
  Widget _buildMetroShell() {
    final pages = [
      const MetroLibraryScreen(),
      const MetroNowPlayingScreen(),
      Scaffold(appBar: AppBar(title: const Text('搜索')), body: const SearchScreen()),
      Scaffold(appBar: AppBar(title: const Text('设置')), body: const SettingsScreen()),
    ];
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.album_outlined), label: '收藏'),
          BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline), label: '正在播放'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: '搜索'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: '设置'),
        ],
      ),
    );
  }

  /// Fluent: Hamburger menu + bottom nav. Pages manage own content.
  Widget _buildFluentShell() {
    final pages = [
      const FluentLibraryScreen(),
      const NowPlayingScreen(),
      const SearchScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        leading: Builder(builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(ctx).openDrawer())),
        title: Text(['音乐库', '播放', '搜索', '设置'][_currentIndex]),
      ),
      drawer: _buildFluentDrawer(),
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.library_music_outlined), label: '音乐库'),
          NavigationDestination(icon: Icon(Icons.play_circle_outline), label: '播放'),
          NavigationDestination(icon: Icon(Icons.search), label: '搜索'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: '设置'),
        ],
      ),
    );
  }

  Drawer _buildFluentDrawer() {
    final theme = Theme.of(context);
    return Drawer(
      child: SafeArea(
        child: ListView(padding: EdgeInsets.zero, children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Text('Groove 音乐', style: theme.textTheme.headlineMedium)),
          ListTile(leading: const Icon(Icons.album_outlined), title: const Text('专辑'),
            selected: _currentIndex == 0,
            onTap: () { setState(() => _currentIndex = 0); Navigator.pop(context); }),
          ListTile(leading: const Icon(Icons.person_outline), title: const Text('艺术家'),
            onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.music_note_outlined), title: const Text('歌曲'),
            onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.queue_music_outlined), title: const Text('播放列表'),
            onTap: () => Navigator.pop(context)),
          const Divider(indent: 16, endIndent: 16),
          ListTile(leading: const Icon(Icons.history), title: const Text('最近播放'),
            onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.refresh), title: const Text('重新扫描'),
            onTap: () { Navigator.pop(context); _scanMusic(); }),
          ListTile(leading: const Icon(Icons.settings_outlined), title: const Text('设置'),
            selected: _currentIndex == 3,
            onTap: () { setState(() => _currentIndex = 3); Navigator.pop(context); }),
        ]),
      ),
    );
  }

  /// WinUI3: sidebar in library screen, bottom nav for narrow screens
  Widget _buildWinUI3Shell() {
    final pages = [
      const WinUI3LibraryScreen(),
      const WinUI3LibraryScreen(),
      const NowPlayingScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: MediaQuery.sizeOf(context).width <= 640
          ? NavigationBar(
              selectedIndex: _currentIndex > 3 ? 3 : _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: '首页'),
                NavigationDestination(icon: Icon(Icons.library_music_outlined), label: '音乐库'),
                NavigationDestination(icon: Icon(Icons.play_circle_outline), label: '播放'),
                NavigationDestination(icon: Icon(Icons.settings_outlined), label: '设置'),
              ],
            )
          : null,
    );
  }
}
