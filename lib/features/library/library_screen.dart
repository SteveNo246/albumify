import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/audio/audio_engine.dart';
import '../../core/models/album.dart';

final albumsProvider = StateProvider<List<Album>>((ref) => []);

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: albums.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.music_off, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('No albums found', style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Text('Add music files to your device', style: theme.textTheme.bodyMedium),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.sizeOf(context).width > 900 ? 5
                    : MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                final isCurrentAlbum = playback.currentTrack?.albumId == album.id;
                return _AlbumCard(
                  album: album,
                  isPlaying: isCurrentAlbum && playback.isPlaying,
                  onTap: () => _showAlbumDetail(context, ref, album),
                );
              },
            ),
    );
  }

  void _showAlbumDetail(BuildContext context, WidgetRef ref, Album album) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album)));
  }
}

class _AlbumCard extends StatelessWidget {
  final Album album;
  final bool isPlaying;
  final VoidCallback onTap;

  const _AlbumCard({required this.album, required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: theme.colorScheme.surface,
                child: album.coverPath != null
                    ? Image.file(
                        File(album.coverPath!),
                        fit: BoxFit.cover,
                      )
                    : Center(
                        child: Icon(Icons.album, size: 48,
                          color: theme.colorScheme.onSurface.withOpacity(0.2)),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: Text(
                album.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Row(
                children: [
                  if (isPlaying) ...[
                    Icon(Icons.equalizer, size: 14, color: theme.colorScheme.primary),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      album.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AlbumDetailScreen extends ConsumerWidget {
  final Album album;
  const AlbumDetailScreen({super.key, required this.album});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sortedTracks = album.sortedTracks;
    final playback = ref.watch(playbackStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text(album.title)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(Icons.album, size: 48,
                      color: theme.colorScheme.onSurface.withOpacity(0.2)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(album.title, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text(album.artist, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('${sortedTracks.length} tracks',
                          style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => ref.read(playbackStateProvider.notifier).playAlbum(album),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Play Album'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final track = sortedTracks[index];
              final isCurrent = playback.currentTrack?.id == track.id;
              return ListTile(
                leading: Text(
                  '${track.trackNumber}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isCurrent ? theme.colorScheme.primary : null,
                  ),
                ),
                title: Text(track.title, style: TextStyle(
                  color: isCurrent ? theme.colorScheme.primary : null,
                  fontWeight: isCurrent ? FontWeight.w600 : null,
                )),
                subtitle: Text(
                  _formatDuration(track.duration),
                  style: theme.textTheme.bodyMedium,
                ),
                trailing: isCurrent && playback.isPlaying
                    ? Icon(Icons.equalizer, color: theme.colorScheme.primary)
                    : null,
                onTap: () => ref.read(playbackStateProvider.notifier)
                    .playTrack(track, contextQueue: sortedTracks),
              );
            }, childCount: sortedTracks.length),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60);
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
