import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/models/album.dart';
import '../fluent_theme.dart';

/// W10M Groove Music style: hamburger menu + album grid + acrylic
class FluentLibraryScreen extends ConsumerWidget {
  const FluentLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('专辑'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {
            // Search handled by parent shell
          }),
        ],
      ),
      drawer: _FluentDrawer(),
      body: albums.isEmpty
          ? Center(child: Text('暂无专辑', style: theme.textTheme.bodyLarge))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.sizeOf(context).width > 900 ? 5
                    : MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 12, mainAxisSpacing: 12,
              ),
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                final isCurrent = playback.currentTrack?.albumId == album.id;
                return _FluentAlbumCard(
                  album: album,
                  isPlaying: isCurrent && playback.isPlaying,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
                );
              },
            ),
    );
  }
}

class _FluentDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AcrylicContainer(
      borderRadius: BorderRadius.zero,
      blurSigma: 40,
      child: Drawer(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Text('Groove 音乐', style: theme.textTheme.headlineMedium),
              ),
              _FluentDrawerItem(icon: Icons.album_outlined, label: '专辑', selected: true),
              _FluentDrawerItem(icon: Icons.person_outline, label: '艺术家'),
              _FluentDrawerItem(icon: Icons.music_note_outlined, label: '歌曲'),
              _FluentDrawerItem(icon: Icons.queue_music_outlined, label: '播放列表'),
              const Divider(indent: 16, endIndent: 16),
              _FluentDrawerItem(icon: Icons.history, label: '最近播放'),
              const Spacer(),
              _FluentDrawerItem(icon: Icons.settings_outlined, label: '设置'),
            ],
          ),
        ),
      ),
    );
  }
}

class _FluentDrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _FluentDrawerItem({required this.icon, required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: selected ? theme.colorScheme.primary : null),
      title: Text(label, style: TextStyle(
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        color: selected ? theme.colorScheme.primary : null)),
      selected: selected,
      selectedTileColor: theme.colorScheme.primary.withOpacity(0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: () => Navigator.pop(context),
    );
  }
}

class _FluentAlbumCard extends StatelessWidget {
  final Album album;
  final bool isPlaying;
  final VoidCallback onTap;

  const _FluentAlbumCard({required this.album, required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final artBytes = albumArtCache[album.id];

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
                child: artBytes != null && artBytes.isNotEmpty
                    ? Image.memory(artBytes, fit: BoxFit.cover)
                    : Center(child: Icon(Icons.album_outlined, size: 48,
                        color: theme.colorScheme.onSurface.withOpacity(0.2))),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
              child: Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isPlaying ? theme.colorScheme.primary : null)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Row(children: [
                if (isPlaying) ...[
                  Icon(Icons.equalizer, size: 14, color: theme.colorScheme.primary),
                  const SizedBox(width: 4),
                ],
                Expanded(child: Text(album.artist, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium)),
                Text('${album.trackCount}首', style: theme.textTheme.labelSmall),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
