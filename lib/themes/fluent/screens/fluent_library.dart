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

class FluentLibraryScreen extends ConsumerStatefulWidget {
  const FluentLibraryScreen({super.key});
  @override
  ConsumerState<FluentLibraryScreen> createState() => _FluentLibraryScreenState();
}

class _FluentLibraryScreenState extends ConsumerState<FluentLibraryScreen> {
  String _currentView = 'albums';
  String _searchQuery = '';
  bool _searchOpen = false;
  final _searchController = TextEditingController();

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  void _onSearchChanged(String q) => setState(() => _searchQuery = q);

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) { _searchQuery = ''; _searchController.clear(); }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(ctx).openDrawer())),
        title: Text(_viewTitle(_currentView)),
        actions: [
          IconButton(icon: Icon(_searchOpen ? Icons.close : Icons.search), onPressed: _toggleSearch),
        ],
      ),
      drawer: _buildDrawer(theme),
      body: Column(children: [
        if (_searchOpen)
          Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: TextField(controller: _searchController, autofocus: true,
              decoration: InputDecoration(hintText: '搜索...', prefixIcon: const Icon(Icons.search), isDense: true,
                suffixIcon: IconButton(icon: const Icon(Icons.close), onPressed: _toggleSearch)),
              onChanged: _onSearchChanged)),
        Expanded(child: _buildBody()),
      ]),
    );
  }

  String _viewTitle(String view) => switch (view) {
    'albums' => '专辑', 'artists' => '艺术家', 'songs' => '歌曲',
    'nowplaying' => '正在播放', 'settings' => '设置', _ => '专辑',
  };

  Widget _buildBody() {
    switch (_currentView) {
      case 'albums': return _FluentAlbumsGrid(searchQuery: _searchQuery);
      case 'artists': return _FluentArtistsList(searchQuery: _searchQuery);
      case 'songs': return _FluentSongsList(searchQuery: _searchQuery);
      case 'nowplaying': return const NowPlayingScreen(embedded: true);
      case 'settings': return const SettingsScreen();
      default: return _FluentAlbumsGrid(searchQuery: _searchQuery);
    }
  }

  void _navigateTo(String view) {
    setState(() { _currentView = view; _searchQuery = ''; _searchController.clear(); _searchOpen = false; });
    Navigator.pop(context);
  }

  Widget _buildDrawer(ThemeData theme) {
    return AcrylicContainer(borderRadius: BorderRadius.zero, blurSigma: 40,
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
        ]))));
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
          ref.read(scanningProvider.notifier).state = true;
          MusicScanner.scanLibrary().then((albums) {
            ref.read(albumsProvider.notifier).state = albums;
            ref.read(scanningProvider.notifier).state = false;
          });
        } else { _navigateTo(view); }
      },
    );
  }
}

class _FluentAlbumsGrid extends ConsumerWidget {
  final String searchQuery;
  const _FluentAlbumsGrid({this.searchQuery = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final filtered = searchQuery.isEmpty ? albums : albums.where((a) =>
      a.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
      a.artist.toLowerCase().contains(searchQuery.toLowerCase())).toList();

    if (filtered.isEmpty) return Center(child: Text(searchQuery.isEmpty ? '暂无专辑' : '未找到匹配的专辑', style: theme.textTheme.bodyLarge));
    return GridView.builder(padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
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
      });
  }
}

class _FluentArtistsList extends ConsumerWidget {
  final String searchQuery;
  const _FluentArtistsList({this.searchQuery = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final theme = Theme.of(context);
    final artistMap = <String, List<dynamic>>{};
    for (final a in albums) { for (final t in a.tracks) artistMap.putIfAbsent(t.artist, () => []).add(t); }
    var sorted = artistMap.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (searchQuery.isNotEmpty) sorted = sorted.where((n) => n.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    if (sorted.isEmpty) return Center(child: Text(searchQuery.isEmpty ? '暂无艺术家' : '未找到匹配的艺术家', style: theme.textTheme.bodyLarge));
    return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: sorted.length,
      itemBuilder: (_, i) {
        final name = sorted[i]; final tracks = artistMap[name]!;
        return ListTile(title: Text(name, style: theme.textTheme.titleMedium),
          subtitle: Text('${tracks.length} 首曲目', style: theme.textTheme.bodyMedium),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArtistDetailScreen(artist: name, tracks: tracks))));
      });
  }
}

class _FluentSongsList extends ConsumerWidget {
  final String searchQuery;
  const _FluentSongsList({this.searchQuery = ''});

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

    if (filtered.isEmpty) return Center(child: Text(searchQuery.isEmpty ? '暂无歌曲' : '未找到匹配的歌曲', style: theme.textTheme.bodyLarge));
    return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 8),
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
      });
  }
}
