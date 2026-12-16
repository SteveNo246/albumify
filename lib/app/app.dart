import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../themes/theme_provider.dart';
import '../themes/theme_mode_enum.dart';
import '../features/library/library_screen.dart';
import '../features/player/now_playing_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/search/search_screen.dart';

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

  static const _screens = [
    LibraryScreen(),
    SearchScreen(),
    NowPlayingScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    // Metro: WP8 style bottom bar with text labels
    if (themeMode == AppThemeMode.metro) {
      return Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.album_outlined), label: '音乐库'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: '搜索'),
            BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline), label: '正在播放'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: '设置'),
          ],
        ),
      );
    }

    // Fluent / WinUI3: NavigationBar for phones, NavigationRail for tablets
    return Scaffold(
      body: Row(
        children: [
          if (MediaQuery.sizeOf(context).width > 640)
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.album_outlined), label: Text('音乐库')),
                NavigationRailDestination(icon: Icon(Icons.search), label: Text('搜索')),
                NavigationRailDestination(icon: Icon(Icons.play_circle_outline), label: Text('播放')),
                NavigationRailDestination(icon: Icon(Icons.settings_outlined), label: Text('设置')),
              ],
            ),
          Expanded(child: IndexedStack(index: _currentIndex, children: _screens)),
        ],
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width <= 640
          ? NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.album_outlined), label: '音乐库'),
                NavigationDestination(icon: Icon(Icons.search), label: '搜索'),
                NavigationDestination(icon: Icon(Icons.play_circle_outline), label: '播放'),
                NavigationDestination(icon: Icon(Icons.settings_outlined), label: '设置'),
              ],
            )
          : null,
    );
  }
}
