import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/models/album.dart';
import '../../../features/settings/settings_screen.dart';
import '../../../shared/track_info.dart';

/// WP8 Xbox Music: Pivot tabs (专辑/艺术家/歌曲) + Now Playing + Settings
/// No bottom navigation bar — Pivot IS the navigation
class MetroLibraryScreen extends ConsumerStatefulWidget {
  const MetroLibraryScreen({super.key});
  @override
  ConsumerState<MetroLibraryScreen> createState() => _MetroLibraryScreenState();
}

class _MetroLibraryScreenState extends ConsumerState<MetroLibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Albumify'),
        actions: [
          IconButton(icon: const Icon(Icons.play_circle_outline), tooltip: '正在播放',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MetroNowPlayingScreen()))),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelStyle: const TextStyle(fontFamily: 'SegoeUI', fontSize: 18, fontWeight: FontWeight.w300),
          unselectedLabelStyle: const TextStyle(fontFamily: 'SegoeUI', fontSize: 18, fontWeight: FontWeight.w300),
          indicatorColor: theme.colorScheme.primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: '专辑'),
            Tab(text: '艺术家'),
            Tab(text: '歌曲'),
            Tab(text: '设置'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MetroAlbumsTab(),
          _MetroArtistsTab(),
          _MetroSongsTab(),
          const SettingsScreen(),
        ],
      ),
    );
  }
}

class _MetroAlbumsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    if (albums.isEmpty) return Center(child: Text('暂无专辑', style: theme.textTheme.bodyLarge));
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        final isCurrent = playback.currentTrack?.albumId == album.id;
        final artBytes = albumArtCache[album.id];
        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Container(width: 56, height: 56, color: theme.colorScheme.surface,
                child: artBytes != null && artBytes.isNotEmpty
                    ? Image.memory(artBytes, fit: BoxFit.cover)
                    : Icon(Icons.album_outlined, size: 28, color: theme.colorScheme.onSurface.withOpacity(0.3))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(color: isCurrent ? theme.colorScheme.primary : null)),
                const SizedBox(height: 2),
                Text(album.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
              ])),
              if (isCurrent && playback.isPlaying) Icon(Icons.equalizer, size: 18, color: theme.colorScheme.primary),
            ])),
        );
      },
    );
  }
}

class _MetroArtistsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final theme = Theme.of(context);
    final artistMap = <String, List<dynamic>>{};
    for (final a in albums) {
      for (final t in a.tracks) {
        artistMap.putIfAbsent(t.artist, () => []).add(t);
      }
    }
    final sorted = artistMap.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (sorted.isEmpty) return Center(child: Text('暂无艺术家', style: theme.textTheme.bodyLarge));
    return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: sorted.length,
      itemBuilder: (_, i) {
        final name = sorted[i];
        final tracks = artistMap[name]!;
        return ListTile(contentPadding: EdgeInsets.zero,
          title: Text(name, style: theme.textTheme.titleLarge),
          subtitle: Text('${tracks.length} 首曲目', style: theme.textTheme.bodyMedium),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => ArtistDetailScreen(artist: name, tracks: tracks))));
      });
  }
}

class _MetroSongsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final allTracks = albums.expand((a) => a.sortedTracks).toList();
    if (allTracks.isEmpty) return Center(child: Text('暂无歌曲', style: theme.textTheme.bodyLarge));
    return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: allTracks.length,
      itemBuilder: (_, i) {
        final t = allTracks[i];
        final isCurrent = playback.currentTrack?.id == t.id;
        return ListTile(contentPadding: EdgeInsets.zero,
          title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: isCurrent ? theme.colorScheme.primary : null)),
          subtitle: Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: const Icon(Icons.info_outline, size: 18), onPressed: () => showTrackInfoDialog(context, t)),
            if (isCurrent && playback.isPlaying) Icon(Icons.equalizer, size: 18, color: theme.colorScheme.primary),
          ]),
          onTap: () => ref.read(playbackStateProvider.notifier).playTrack(t, contextQueue: allTracks),
          onLongPress: () => showTrackInfoDialog(context, t));
      });
  }
}

/// Metro Now Playing: black background, large album art, flat controls
class MetroNowPlayingScreen extends ConsumerStatefulWidget {
  const MetroNowPlayingScreen({super.key});
  @override
  ConsumerState<MetroNowPlayingScreen> createState() => _MetroNowPlayingScreenState();
}

class _MetroNowPlayingScreenState extends ConsumerState<MetroNowPlayingScreen> {
  Uint8List? _art;
  String? _albumId;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final ctrl = ref.read(playbackStateProvider.notifier);

    if (state.currentTrack == null) {
      return Scaffold(backgroundColor: Colors.black,
        appBar: AppBar(title: const Text('正在播放')),
        body: Center(child: Text('暂无播放', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white))));
    }
    final track = state.currentTrack!;
    if (track.albumId != _albumId) { _albumId = track.albumId; _art = albumArtCache[track.albumId]; }

    return Scaffold(backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('正在播放')),
      body: SafeArea(child: Column(children: [
        Expanded(flex: 7, child: Padding(padding: const EdgeInsets.all(16),
          child: _art != null && _art!.isNotEmpty
              ? Image.memory(_art!, fit: BoxFit.contain)
              : Container(color: const Color(0xFF1D1D1D),
                  child: Icon(Icons.album_outlined, size: 120, color: Colors.white.withOpacity(0.2))))),
        Expanded(flex: 3, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(track.title, style: const TextStyle(fontFamily: 'SegoeUI', fontSize: 22, fontWeight: FontWeight.w300, color: Colors.white),
              maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text('${track.artist} — ${track.album}', style: TextStyle(fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w300, color: Colors.white.withOpacity(0.7)),
              maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Row(children: [
              Text(_fmt(state.position), style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6))),
              Expanded(child: SliderTheme(data: SliderThemeData(
                activeTrackColor: theme.colorScheme.primary, inactiveTrackColor: Colors.white.withOpacity(0.2),
                thumbColor: theme.colorScheme.primary, trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5)),
                child: Slider(value: state.duration.inMilliseconds > 0
                    ? (state.position.inMilliseconds / state.duration.inMilliseconds).clamp(0.0, 1.0) : 0.0,
                  onChanged: (v) { if (state.duration.inMilliseconds > 0) ctrl.seek(Duration(milliseconds: (v * state.duration.inMilliseconds).round())); }))),
              Text(_fmt(state.duration), style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6))),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              SizedBox(width: 48, height: 48, child: IconButton(icon: Icon(state.loopMode == LoopMode.one ? Icons.repeat_one : state.loopMode == LoopMode.all ? Icons.repeat : Icons.repeat_outlined,
                size: 24, color: state.loopMode != LoopMode.off ? theme.colorScheme.primary : Colors.white), onPressed: ctrl.cycleLoopMode)),
              const SizedBox(width: 12),
              SizedBox(width: 48, height: 48, child: IconButton(icon: const Icon(Icons.skip_previous, size: 28, color: Colors.white), onPressed: ctrl.previous)),
              const SizedBox(width: 12),
              SizedBox(width: 56, height: 56, child: IconButton(icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow, size: 36, color: Colors.white), onPressed: ctrl.togglePlayPause)),
              const SizedBox(width: 12),
              SizedBox(width: 48, height: 48, child: IconButton(icon: const Icon(Icons.skip_next, size: 28, color: Colors.white), onPressed: ctrl.next)),
              const SizedBox(width: 12),
              SizedBox(width: 48, height: 48, child: IconButton(icon: Icon(Icons.shuffle, size: 24, color: state.shuffleModeEnabled ? theme.colorScheme.primary : Colors.white), onPressed: ctrl.toggleShuffle)),
            ]),
          ]))),
      ])));
  }

  String _fmt(Duration d) => '${d.inMinutes}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}
