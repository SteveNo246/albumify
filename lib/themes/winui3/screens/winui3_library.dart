import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/audio/metadata_parser.dart';
import '../../../shared/track_info.dart';
import '../../../core/models/album.dart';
import '../../../core/models/track.dart';
import '../../../features/player/now_playing_screen.dart';
import '../../../features/settings/settings_screen.dart';

class WinUI3LibraryScreen extends ConsumerStatefulWidget {
  const WinUI3LibraryScreen({super.key});
  @override
  ConsumerState<WinUI3LibraryScreen> createState() => _WinUI3LibraryScreenState();
}

class _WinUI3LibraryScreenState extends ConsumerState<WinUI3LibraryScreen> {
  String _currentView = 'albums';
  bool _sidebarOpen = false;
  String _searchQuery = '';
  bool _inlineSearchOpen = false;
  final _searchController = TextEditingController();

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  void _onSearchChanged(String q) {
    setState(() => _searchQuery = q);
  }

  void _toggleInlineSearch() {
    setState(() {
      _inlineSearchOpen = !_inlineSearchOpen;
      if (!_inlineSearchOpen) {
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Row(children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _sidebarOpen ? 240 : 48,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(color: theme.colorScheme.surface),
            child: Stack(children: [
              Positioned(top: 8, left: 4, child: SizedBox(width: 40, height: 40,
                child: IconButton(icon: Icon(_sidebarOpen ? Icons.menu_open : Icons.menu, size: 20),
                  padding: EdgeInsets.zero,
                  onPressed: () => setState(() => _sidebarOpen = !_sidebarOpen)))),
              Padding(padding: const EdgeInsets.only(top: 52),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Search: always same position, icon when collapsed, field when expanded
                  Padding(padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
                    child: SizedBox(height: 40,
                      child: _sidebarOpen
                        ? TextField(controller: _searchController,
                            decoration: InputDecoration(hintText: '搜索', prefixIcon: const Icon(Icons.search, size: 18), isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                            onChanged: _onSearchChanged)
                        : _navItem(Icons.search, '搜索', null, onTap: () {
                            setState(() => _sidebarOpen = true);
                          }))),
                  _navItem(Icons.library_music_outlined, '专辑', 'albums'),
                  _navItem(Icons.person_outline, '艺术家', 'artists'),
                  _navItem(Icons.music_note_outlined, '歌曲', 'songs'),
                  _navItem(Icons.play_circle_outline, '正在播放', 'nowplaying'),
                  const Spacer(),
                  _navItem(Icons.refresh, '扫描', 'rescan'),
                  _navItem(Icons.settings_outlined, '设置', 'settings'),
                  const SizedBox(height: 8),
                ])),
            ]),
          ),
          // Main content with optional inline search bar
          Expanded(child: Column(children: [
            // Inline search bar (when sidebar collapsed and search toggled)
            if (_inlineSearchOpen && !_sidebarOpen)
              Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: TextField(controller: _searchController, autofocus: true,
                  decoration: InputDecoration(hintText: '搜索...', prefixIcon: const Icon(Icons.search), isDense: true,
                    suffixIcon: IconButton(icon: const Icon(Icons.close), onPressed: _toggleInlineSearch)),
                  onChanged: _onSearchChanged)),
            Expanded(child: _buildContent()),
          ])),
        ]),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, String? view, {VoidCallback? onTap}) {
    final selected = view != null && _currentView == view;
    final theme = Theme.of(context);
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Material(color: selected ? theme.colorScheme.primary.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(onTap: onTap ?? () {
          if (view == 'rescan') {
            ref.read(scanningProvider.notifier).state = true;
            MusicScanner.scanLibrary().then((albums) {
              ref.read(albumsProvider.notifier).state = albums;
              ref.read(scanningProvider.notifier).state = false;
            });
          } else if (view != null) {
            setState(() { _currentView = view; _searchQuery = ''; _searchController.clear(); _inlineSearchOpen = false; });
          }
        }, borderRadius: BorderRadius.circular(4),
          child: SizedBox(height: 40,
            child: Row(children: [
              const SizedBox(width: 8),
              Icon(icon, size: 16, color: selected ? theme.colorScheme.primary : null),
              if (_sidebarOpen) ...[
                const SizedBox(width: 12),
                Flexible(child: Text(label, overflow: TextOverflow.clip, style: TextStyle(fontSize: 13, fontFamily: 'SegoeUI',
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? theme.colorScheme.primary : null))),
              ],
            ])))));
  }

  Widget _buildContent() {
    switch (_currentView) {
      case 'albums': return _WinAlbumsView(searchQuery: _searchQuery);
      case 'artists': return _WinArtistsView(searchQuery: _searchQuery);
      case 'songs': return _WinSongsView(searchQuery: _searchQuery);
      case 'nowplaying': return const NowPlayingScreen(embedded: true);
      case 'settings': return const SettingsScreen();
      default: return _WinAlbumsView(searchQuery: _searchQuery);
    }
  }
}

class _WinAlbumsView extends ConsumerWidget {
  final String searchQuery;
  const _WinAlbumsView({this.searchQuery = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final filtered = searchQuery.isEmpty ? albums : albums.where((a) =>
      a.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
      a.artist.toLowerCase().contains(searchQuery.toLowerCase())).toList();

    if (filtered.isEmpty) return Center(child: Text(searchQuery.isEmpty ? '暂无专辑' : '未找到匹配的专辑', style: theme.textTheme.bodyLarge));
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Row(children: [Text('专辑', style: theme.textTheme.headlineMedium)])),
      Expanded(child: GridView.builder(padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.sizeOf(context).width > 900 ? 5 : MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
          childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: filtered.length,
        itemBuilder: (_, i) {
          final album = filtered[i];
          final isCurrent = playback.currentTrack?.albumId == album.id;
          final artBytes = albumArtCache[album.id];
          return Card(clipBehavior: Clip.antiAlias, child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Container(width: double.infinity, color: theme.colorScheme.surface,
                child: artBytes != null && artBytes.isNotEmpty ? Image.memory(artBytes, fit: BoxFit.cover)
                    : Center(child: Icon(Icons.album_outlined, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.2))))),
              Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
                child: Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(color: isCurrent ? theme.colorScheme.primary : null))),
              Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                child: Row(children: [
                  if (isCurrent && playback.isPlaying) ...[Icon(Icons.equalizer, size: 14, color: theme.colorScheme.primary), const SizedBox(width: 4)],
                  Expanded(child: Text(album.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium)),
                  Text('${album.trackCount}首', style: theme.textTheme.labelSmall),
                ])),
            ])));
        })),
    ]);
  }
}

class _WinArtistsView extends ConsumerWidget {
  final String searchQuery;
  const _WinArtistsView({this.searchQuery = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final theme = Theme.of(context);
    final artistMap = <String, List<dynamic>>{};
    for (final a in albums) {
      for (final t in a.tracks) artistMap.putIfAbsent(t.artist, () => []).add(t);
    }
    var sorted = artistMap.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (searchQuery.isNotEmpty) {
      sorted = sorted.where((name) => name.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    }
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text('艺术家', style: theme.textTheme.headlineMedium)),
      Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: sorted.length,
        itemBuilder: (_, i) {
          final name = sorted[i];
          final tracks = artistMap[name]!;
          return ListTile(title: Text(name, style: theme.textTheme.titleMedium),
            subtitle: Text('${tracks.length} 首�+�目', style: theme.textTheme.bodyMedium),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => ArtistDetailScreen(artist: name, tracks: tracks))));
        })),
    ]);
  }
}

class _WinSongsView extends ConsumerWidget {
  final String searchQuery;
  const _WinSongsView({this.searchQuery = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final allTracks = albums.expand((a) => a.sortedTracks).toList();
    final filtered = searchQuery.isEmpty ? allTracks : allTracks.where((t) =>
      t.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
      t.artist.toLowerCase().contains(searchQuery.toLowerCase()) ||
      t.album.toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text('歌曲', style: theme.textTheme.headlineMedium)),
      Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filtered.length,
        itemBuilder: (_, i) {
          final t = filtered[i];
          final isCurrent = playback.currentTrack?.id == t.id;
          return ListTile(
            title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: isCurrent ? theme.colorScheme.primary : null)),
            subtitle: Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.info_outline, size: 18), onPressed: () => showTrackInfoDialog(context, t)),
              if (isCurrent && playback.isPlaying) Icon(Icons.equalizer, color: theme.colorScheme.primary),
            ]),
            onTap: () => ref.read(playbackStateProvider.notifier).playTrack(t, contextQueue: allTracks),
            onLongPress: () => showTrackInfoDialog(context, t));
        })),
    ]);
  }
}
