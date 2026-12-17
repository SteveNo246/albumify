import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/models/album.dart';
import '../fluent_theme.dart';
import '../../../core/audio/metadata_parser.dart';
import '../../../shared/track_info.dart';
import '../../../features/settings/settings_screen.dart';
import '../../../features/player/now_playing_screen.dart';

/// W10M Groove Music: hamburger menu only, no bottom nav bar
class FluentLibraryScreen extends ConsumerStatefulWidget {
  const FluentLibraryScreen({super.key});
  @override
  ConsumerState<FluentLibraryScreen> createState() => _FluentLibraryScreenState();
}

class _FluentLibraryScreenState extends ConsumerState<FluentLibraryScreen> {
  String _currentView = 'albums'; // albums, artists, songs, nowplaying, settings

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(ctx).openDrawer())),
        title: Text(_viewTitle(_currentView)),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => _showSearch(context)),
        ],
      ),
      drawer: _buildDrawer(theme),
      body: _buildBody(_currentView),
    );
  }

  String _viewTitle(String view) => switch (view) {
    'albums' => '专辑',
    'artists' => '艺术家',
    'songs' => '歌曲',
    'nowplaying' => '正在播放',
    'settings' => '设置',
    _ => '专辑',
  };

  Widget _buildBody(String view) {
    switch (view) {
      case 'albums': return const _FluentAlbumsGrid();
      case 'artists': return const _FluentArtistsList();
      case 'songs': return const _FluentSongsList();
      case 'nowplaying': return const NowPlayingScreen();
      case 'settings': return const SettingsScreen();
      default: return const _FluentAlbumsGrid();
    }
  }

  void _navigateTo(String view) {
    setState(() => _currentView = view);
    Navigator.pop(context);
  }

  void _showSearch(BuildContext context) {
    showSearch(context: context, delegate: _FluentSearchDelegate(ref));
  }

  Widget _buildDrawer(ThemeData theme) {
    return AcrylicContainer(
      borderRadius: BorderRadius.zero, blurSigma: 40,
      child: Drawer(backgroundColor: Colors.transparent, elevation: 0,
        child: SafeArea(child: ListView(padding: EdgeInsets.zero, children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Text('Albumify', style: theme.textTheme.headlineMedium)),
          _drawerItem(Icons.album_outlined, '专辑', 'albums'),
          _drawerItem(Icons.person_outline, '艺术家', 'artists'),
          _drawerItem(Icons.music_note_outlined, '歌曲', 'songs'),
          _drawerItem(Icons.play_circle_outline, '正在播放', 'nowplaying'),
          const Divider(indent: 16, endIndent: 16),
          _drawerItem(Icons.refresh, '重新扫描', 'rescan'),
          _drawerItem(Icons.settings_outlined, '设置', 'settings'),
        ]))),
    );
  }

  Widget _drawerItem(IconData icon, String label, String view) {
    final selected = _currentView == view;
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: selected ? theme.colorScheme.primary : null),
      title: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        color: selected ? theme.colorScheme.primary : null)),
      selected: selected, selectedTileColor: theme.colorScheme.primary.withOpacity(0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: () {
        if (view == 'rescan') {
          Navigator.pop(context);
          // Trigger rescan via provider
          ref.read(scanningProvider.notifier).state = true;
          MusicScanner.scanLibrary().then((albums) {
            ref.read(albumsProvider.notifier).state = albums;
            ref.read(scanningProvider.notifier).state = false;
          });
        } else {
          _navigateTo(view);
        }
      },
    );
  }
}

class _FluentAlbumsGrid extends ConsumerWidget {
  const _FluentAlbumsGrid();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    if (albums.isEmpty) return Center(child: Text('暂无专辑', style: theme.textTheme.bodyLarge));
    return GridView.builder(padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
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
      });
  }
}

class _FluentArtistsList extends ConsumerWidget {
  const _FluentArtistsList();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final theme = Theme.of(context);
    final artistMap = <String, List<dynamic>>{};
    for (final a in albums) {
      for (final t in a.tracks) artistMap.putIfAbsent(t.artist, () => []).add(t);
    }
    final sorted = artistMap.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (sorted.isEmpty) return Center(child: Text('暂无艺术家', style: theme.textTheme.bodyLarge));
    return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: sorted.length,
      itemBuilder: (_, i) {
        final name = sorted[i];
        final tracks = artistMap[name]!.cast<dynamic>();
        return ListTile(title: Text(name, style: theme.textTheme.titleMedium),
          subtitle: Text('${tracks.length} 首曲目', style: theme.textTheme.bodyMedium),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => ArtistDetailScreen(artist: name, tracks: tracks))));
      });
  }
}

class _FluentSongsList extends ConsumerWidget {
  const _FluentSongsList();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final allTracks = albums.expand((a) => a.sortedTracks).toList();
    if (allTracks.isEmpty) return Center(child: Text('暂无歌曲', style: theme.textTheme.bodyLarge));
    return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 8),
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
      });
  }
}

class _FluentSearchDelegate extends SearchDelegate {
  final WidgetRef ref;
  _FluentSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
  @override
  Widget buildResults(BuildContext context) => _buildSuggestions(context);
  @override
  Widget buildSuggestions(BuildContext context) => _buildSuggestions(context);

  Widget _buildSuggestions(BuildContext context) {
    final albums = ref.read(albumsProvider);
    final q = query.toLowerCase();
    final matches = <dynamic>[];
    for (final a in albums) {
      for (final t in a.tracks) {
        if (t.title.toLowerCase().contains(q) || t.artist.toLowerCase().contains(q)) matches.add(t);
      }
    }
    final theme = Theme.of(context);
    if (matches.isEmpty) return Center(child: Text('未找到结果', style: theme.textTheme.bodyLarge));
    return ListView.builder(itemCount: matches.length,
      itemBuilder: (_, i) {
        final t = matches[i] as dynamic;
        return ListTile(title: Text(t.title), subtitle: Text(t.artist),
          onTap: () {
            final all = albums.expand((a) => a.tracks).toList();
            ref.read(playbackStateProvider.notifier).playTrack(t, contextQueue: all);
            close(context, null);
          });
      });
  }
}
