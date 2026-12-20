import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/models/album.dart';
import '../../../features/settings/settings_screen.dart';
import '../../../shared/track_info.dart';
import '../metro_theme.dart';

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
    return Scaffold(
      backgroundColor: MetroColors.darkBg,
      appBar: AppBar(
        backgroundColor: MetroColors.appBarBg,
        title: const Text('Albumify'),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_circle_outline, color: Colors.white),
            tooltip: '正在播放',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MetroNowPlayingScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: MetroColors.appBarBg,
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withOpacity(0.4),
              labelStyle: const TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 36,
                fontWeight: FontWeight.w300,
              ),
              unselectedLabelStyle: const TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 36,
                fontWeight: FontWeight.w300,
              ),
              indicatorColor: MetroColors.accent,
              indicatorWeight: 4,
              indicatorSize: TabBarIndicatorSize.label,
              labelPadding: const EdgeInsets.only(right: 24, bottom: 12),
              padding: EdgeInsets.zero,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: '专辑'),
                Tab(text: '艺术家'),
                Tab(text: '歌曲'),
                Tab(text: '设置'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _MetroAlbumsTab(),
                _MetroArtistsTab(),
                _MetroSongsTab(),
                const SettingsScreen(),
              ],
            ),
          ),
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
    if (albums.isEmpty) {
      return const Center(
        child: Text('暂无专辑',
            style: TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 20,
                color: Colors.white)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        final isCurrent = playback.currentTrack?.albumId == album.id;
        final artBytes = albumArtCache[album.id];
        return InkWell(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Container(
                width: 62,
                height: 62,
                color: MetroColors.darkSurface,
                child: artBytes != null && artBytes.isNotEmpty
                    ? Image.memory(artBytes, fit: BoxFit.cover)
                    : Icon(Icons.album_outlined,
                        size: 30, color: Colors.white.withOpacity(0.3)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(album.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'SegoeUI',
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            color: isCurrent
                                ? MetroColors.accent
                                : Colors.white,
                          )),
                      const SizedBox(height: 2),
                      Text(album.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'SegoeUI',
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.7),
                          )),
                    ]),
              ),
              if (isCurrent && playback.isPlaying)
                const Icon(Icons.equalizer,
                    size: 24, color: MetroColors.accent),
            ]),
          ),
        );
      },
    );
  }
}

class _MetroArtistsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final artistMap = <String, List<dynamic>>{};
    for (final a in albums) {
      for (final t in a.tracks) {
        artistMap.putIfAbsent(t.artist, () => []).add(t);
      }
    }
    final sorted = artistMap.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (sorted.isEmpty) {
      return const Center(
        child: Text('暂无艺术家',
            style: TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 20,
                color: Colors.white)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
      itemCount: sorted.length,
      itemBuilder: (_, i) {
        final name = sorted[i];
        final tracks = artistMap[name]!;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(name,
              style: const TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 28,
                fontWeight: FontWeight.w300,
                color: Colors.white,
              )),
          subtitle: Text('${tracks.length} 首曲目',
              style: TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 20,
                color: Colors.white.withOpacity(0.7),
              )),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      ArtistDetailScreen(artist: name, tracks: tracks))),
        );
      },
    );
  }
}

class _MetroSongsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final allTracks = albums.expand((a) => a.sortedTracks).toList();
    if (allTracks.isEmpty) {
      return const Center(
        child: Text('暂无歌曲',
            style: TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 20,
                color: Colors.white)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
      itemCount: allTracks.length,
      itemBuilder: (_, i) {
        final t = allTracks[i];
        final isCurrent = playback.currentTrack?.id == t.id;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 28,
                fontWeight: FontWeight.w300,
                color: isCurrent ? MetroColors.accent : Colors.white,
              )),
          subtitle: Text(t.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'SegoeUI',
                fontSize: 20,
                color: Colors.white.withOpacity(0.7),
              )),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
                icon: const Icon(Icons.info_outline,
                    size: 24, color: Colors.white),
                onPressed: () => showTrackInfoDialog(context, t)),
            if (isCurrent && playback.isPlaying)
              const Icon(Icons.equalizer,
                  size: 24, color: MetroColors.accent),
          ]),
          onTap: () => ref
              .read(playbackStateProvider.notifier)
              .playTrack(t, contextQueue: allTracks),
          onLongPress: () => showTrackInfoDialog(context, t),
        );
      },
    );
  }
}

class MetroNowPlayingScreen extends ConsumerStatefulWidget {
  const MetroNowPlayingScreen({super.key});
  @override
  ConsumerState<MetroNowPlayingScreen> createState() =>
      _MetroNowPlayingScreenState();
}

class _MetroNowPlayingScreenState
    extends ConsumerState<MetroNowPlayingScreen> {
  Uint8List? _art;
  String? _albumId;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(playbackStateProvider);
    final ctrl = ref.read(playbackStateProvider.notifier);

    if (state.currentTrack == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            backgroundColor: MetroColors.appBarBg,
            title: const Text('正在播放')),
        body: const Center(
            child: Text('暂无播放',
                style: TextStyle(
                    fontFamily: 'SegoeUI',
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                    color: Colors.white))),
      );
    }
    final track = state.currentTrack!;
    if (track.albumId != _albumId) {
      _albumId = track.albumId;
      _art = albumArtCache[track.albumId];
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: MetroColors.appBarBg,
          title: const Text('正在播放')),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            flex: 7,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _art != null && _art!.isNotEmpty
                  ? Image.memory(_art!, fit: BoxFit.contain)
                  : Container(
                      color: MetroColors.darkSurface,
                      child: Icon(Icons.album_outlined,
                          size: 120, color: Colors.white.withOpacity(0.2))),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(track.title,
                        style: const TextStyle(
                            fontFamily: 'SegoeUI',
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text('${track.artist} — ${track.album}',
                        style: TextStyle(
                            fontFamily: 'SegoeUI',
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.7)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    Row(children: [
                      Text(_fmt(state.position),
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.6))),
                      Expanded(
                        child: SliderTheme(
                          data: SliderThemeData(
                            activeTrackColor: MetroColors.accent,
                            inactiveTrackColor:
                                Colors.white.withOpacity(0.2),
                            thumbColor: MetroColors.accent,
                            trackHeight: 4,
                            thumbShape:
                                const RoundSliderThumbShape(
                                    enabledThumbRadius: 6),
                          ),
                          child: Slider(
                            value: state.duration.inMilliseconds > 0
                                ? (state.position.inMilliseconds /
                                        state.duration.inMilliseconds)
                                    .clamp(0.0, 1.0)
                                : 0.0,
                            onChanged: (v) {
                              if (state.duration.inMilliseconds > 0) {
                                ctrl.seek(Duration(
                                    milliseconds: (v *
                                            state.duration.inMilliseconds)
                                        .round()));
                              }
                            },
                          ),
                        ),
                      ),
                      Text(_fmt(state.duration),
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.6))),
                    ]),
                    const SizedBox(height: 8),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: IconButton(
                              icon: Icon(
                                state.loopMode == LoopMode.one
                                    ? Icons.repeat_one
                                    : state.loopMode == LoopMode.all
                                        ? Icons.repeat
                                        : Icons.repeat_outlined,
                                size: 32,
                                color: state.loopMode != LoopMode.off
                                    ? MetroColors.accent
                                    : Colors.white,
                              ),
                              onPressed: ctrl.cycleLoopMode,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: IconButton(
                              icon: const Icon(Icons.skip_previous,
                                  size: 40, color: Colors.white),
                              onPressed: ctrl.previous,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 62,
                            height: 62,
                            child: IconButton(
                              icon: Icon(
                                state.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                size: 48,
                                color: Colors.white,
                              ),
                              onPressed: ctrl.togglePlayPause,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: IconButton(
                              icon: const Icon(Icons.skip_next,
                                  size: 40, color: Colors.white),
                              onPressed: ctrl.next,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: IconButton(
                              icon: Icon(Icons.shuffle,
                                  size: 32,
                                  color: state.shuffleModeEnabled
                                      ? MetroColors.accent
                                      : Colors.white),
                              onPressed: ctrl.toggleShuffle,
                            ),
                          ),
                        ]),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}
