import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/audio/metadata_parser.dart';
import '../../../shared/track_info.dart';
import '../../../core/models/album.dart';
import '../../../features/player/now_playing_screen.dart';
import '../../../features/settings/settings_screen.dart';

/// Win11 Media Player mobile: NavigationView sidebar, no bottom nav bar
class WinUI3LibraryScreen extends ConsumerStatefulWidget {
  const WinUI3LibraryScreen({super.key});
  @override
  ConsumerState<WinUI3LibraryScreen> createState() => _WinUI3LibraryScreenState();
}

class _WinUI3LibraryScreenState extends ConsumerState<WinUI3LibraryScreen> {
  String _currentView = 'albums';
  bool _sidebarOpen = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Row(children: [
          // Collapsible sidebar with clip to prevent overflow during animation
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _sidebarOpen ? 200 : 48,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(color: theme.colorScheme.surface),
            child: Stack(children: [
              // Toggle button aligned with nav items
              Positioned(top: 8, left: 4, child: SizedBox(
                width: 40, height: 40,
                child: IconButton(
                  icon: Icon(_sidebarOpen ? Icons.menu_open : Icons.menu, size: 20),
                  padding: EdgeInsets.zero,
                  onPressed: () => setState(() => _sidebarOpen = !_sidebarOpen)))),
              // Nav items below toggle
              Padding(padding: const EdgeInsets.only(top: 52),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Search replaces home position — icon when collapsed, field when expanded
                  if (_sidebarOpen)
                    Padding(padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
                      child: SizedBox(height: 40,
                        child: TextField(decoration: InputDecoration(hintText: '搜索', prefixIcon: const Icon(Icons.search, size: 18), isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                          onChanged: (_) {})))
                  else
                    _navItem(Icons.search, '搜索', 'search'),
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
          // Main content
          Expanded(child: _buildContent()),
        ]),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, String view) {
    final selected = _currentView == view;
    final theme = Theme.of(context);
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Material(color: selected ? theme.colorScheme.primary.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(onTap: () {
          if (view == 'rescan') {
            ref.read(scanningProvider.notifier).state = true;
            MusicScanner.scanLibrary().then((albums) {
              ref.read(albumsProvider.notifier).state = albums;
              ref.read(scanningProvider.notifier).state = false;
            });
          } else {
            setState(() => _currentView = view);
          }
        }, borderRadius: BorderRadius.circular(4),
          child: SizedBox(height: 40,
            child: Row(children: [
              const SizedBox(width: 8),
              Icon(icon, size: 20, color: selected ? theme.colorScheme.primary : null),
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
      case 'albums': return const _WinAlbumsView();
      case 'artists': return const _WinArtistsView();
      case 'songs': return const _WinSongsView();
      case 'nowplaying': return const NowPlayingScreen(embedded: true);
      case 'settings': return const SettingsScreen();
      default: return const _WinAlbumsView();
    }
  }
}

class _WinAlbumsView extends ConsumerWidget {
  const _WinAlbumsView();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    if (albums.isEmpty) return Center(child: Text('暂无专辑', style: theme.textTheme.bodyLarge));
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [Text('专辑', style: theme.textTheme.headlineMedium)])),
      Expanded(child: GridView.builder(padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.sizeOf(context).width > 900 ? 5 : MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
          childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: albums.length,
        itemBuilder: (_, i) {
          final album = albums[i];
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
  const _WinArtistsView();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final theme = Theme.of(context);
    final artistMap = <String, List<dynamic>>{};
    for (final a in albums) {
      for (final t in a.tracks) artistMap.putIfAbsent(t.artist, () => []).add(t);
    }
    final sorted = artistMap.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text('艺术家', style: theme.textTheme.headlineMedium)),
      Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: sorted.length,
        itemBuilder: (_, i) {
          final name = sorted[i];
          final tracks = artistMap[name]!;
          return ListTile(title: Text(name, style: theme.textTheme.titleMedium),
            subtitle: Text('${tracks.length} 首曲目', style: theme.textTheme.bodyMedium),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => ArtistDetailScreen(artist: name, tracks: tracks))));
        })),
    ]);
  }
}

class _WinSongsView extends ConsumerWidget {
  const _WinSongsView();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final allTracks = albums.expand((a) => a.sortedTracks).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text('歌曲', style: theme.textTheme.headlineMedium)),
      Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: allTracks.length,
        itemBuilder: (_, i) {
          final t = allTracks[i];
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
