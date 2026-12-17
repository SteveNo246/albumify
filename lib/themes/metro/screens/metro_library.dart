import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/models/album.dart';

/// WP8 Xbox Music style: Pivot navigation with horizontal swipe tabs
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
      appBar: AppBar(
        title: const Text('音乐+视频'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelStyle: const TextStyle(
            fontFamily: 'SegoeUI', fontSize: 18, fontWeight: FontWeight.w300),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'SegoeUI', fontSize: 18, fontWeight: FontWeight.w300),
          indicatorColor: theme.colorScheme.primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: '专辑'),
            Tab(text: '艺术家'),
            Tab(text: '歌曲'),
            Tab(text: '播放列表'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _MetroAlbumsTab(),
          _MetroArtistsTab(),
          _MetroSongsTab(),
          _MetroPlaylistsTab(),
        ],
      ),
    );
  }
}

class _MetroAlbumsTab extends ConsumerWidget {
  const _MetroAlbumsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);

    if (albums.isEmpty) {
      return Center(child: Text('暂无专辑', style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        final isCurrent = playback.currentTrack?.albumId == album.id;
        return _MetroAlbumTile(
          album: album,
          isPlaying: isCurrent && playback.isPlaying,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
        );
      },
    );
  }
}

class _MetroAlbumTile extends StatelessWidget {
  final Album album;
  final bool isPlaying;
  final VoidCallback onTap;

  const _MetroAlbumTile({required this.album, required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final artBytes = albumArtCache[album.id];

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              color: theme.colorScheme.surface,
              child: artBytes != null && artBytes.isNotEmpty
                  ? Image.memory(artBytes, fit: BoxFit.cover)
                  : Icon(Icons.album_outlined, size: 28,
                      color: theme.colorScheme.onSurface.withOpacity(0.3)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isPlaying ? theme.colorScheme.primary : null)),
                  const SizedBox(height: 2),
                  Text(album.artist, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            if (isPlaying)
              Icon(Icons.equalizer, size: 18, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}

class _MetroArtistsTab extends ConsumerWidget {
  const _MetroArtistsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final theme = Theme.of(context);
    final artists = <String>{};
    for (final a in albums) artists.add(a.artist);
    final sorted = artists.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    if (sorted.isEmpty) {
      return Center(child: Text('暂无艺术家', style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(sorted[index],
            style: theme.textTheme.titleLarge),
        );
      },
    );
  }
}

class _MetroSongsTab extends ConsumerWidget {
  const _MetroSongsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final allTracks = albums.expand((a) => a.sortedTracks).toList();

    if (allTracks.isEmpty) {
      return Center(child: Text('暂无歌曲', style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: allTracks.length,
      itemBuilder: (context, index) {
        final track = allTracks[index];
        final isCurrent = playback.currentTrack?.id == track.id;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: isCurrent ? theme.colorScheme.primary : null)),
          subtitle: Text(track.artist, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium),
          trailing: isCurrent && playback.isPlaying
              ? Icon(Icons.equalizer, size: 18, color: theme.colorScheme.primary)
              : null,
          onTap: () => ref.read(playbackStateProvider.notifier)
              .playTrack(track, contextQueue: allTracks),
        );
      },
    );
  }
}

class _MetroPlaylistsTab extends StatelessWidget {
  const _MetroPlaylistsTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text('播放列表功能开发中', style: theme.textTheme.bodyLarge),
    );
  }
}
