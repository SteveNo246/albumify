import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/library/library_screen.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/models/album.dart';

/// Win11 Media Player style: NavigationView sidebar + album grid/list toggle
class WinUI3LibraryScreen extends ConsumerStatefulWidget {
  const WinUI3LibraryScreen({super.key});

  @override
  ConsumerState<WinUI3LibraryScreen> createState() => _WinUI3LibraryScreenState();
}

class _WinUI3LibraryScreenState extends ConsumerState<WinUI3LibraryScreen> {
  int _selectedNav = 0;
  bool _isGridView = true;

  @override
  Widget build(BuildContext context) {
    final albums = ref.watch(albumsProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width > 640;

    return Scaffold(
      body: Row(
        children: [
          // NavigationView sidebar
          if (isWide)
            Container(
              width: 200,
              color: theme.colorScheme.surface,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: '搜索',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          isDense: true,
                        ),
                        onChanged: (_) {},
                      ),
                    ),
                    const SizedBox(height: 8),
                    _WinNavItem(icon: Icons.home_outlined, label: '首页',
                      selected: _selectedNav == 0, onTap: () => setState(() => _selectedNav = 0)),
                    _WinNavItem(icon: Icons.library_music_outlined, label: '音乐库',
                      selected: _selectedNav == 1, onTap: () => setState(() => _selectedNav = 1)),
                    _WinNavItem(icon: Icons.queue_music_outlined, label: '播放队列',
                      selected: _selectedNav == 2, onTap: () => setState(() => _selectedNav = 2)),
                    _WinNavItem(icon: Icons.playlist_play, label: '播放列表',
                      selected: _selectedNav == 3, onTap: () => setState(() => _selectedNav = 3)),
                    const Spacer(),
                    _WinNavItem(icon: Icons.settings_outlined, label: '设置',
                      selected: _selectedNav == 4, onTap: () => setState(() => _selectedNav = 4)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          // Main content
          Expanded(
            child: SafeArea(
              child: Column(
                children: [
                  // Top bar with title + view toggle
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        if (!isWide)
                          IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
                        Text('专辑', style: theme.textTheme.headlineMedium),
                        const Spacer(),
                        IconButton(
                          icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
                          tooltip: _isGridView ? '列表视图' : '网格视图',
                          onPressed: () => setState(() => _isGridView = !_isGridView),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Expanded(
                    child: albums.isEmpty
                        ? Center(child: Text('暂无专辑', style: theme.textTheme.bodyLarge))
                        : _isGridView
                            ? _buildGrid(albums, playback, theme)
                            : _buildList(albums, playback, theme),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      // Bottom nav for narrow screens
      bottomNavigationBar: !isWide
          ? NavigationBar(
              selectedIndex: _selectedNav,
              onDestinationSelected: (i) => setState(() => _selectedNav = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: '首页'),
                NavigationDestination(icon: Icon(Icons.library_music_outlined), label: '音乐库'),
                NavigationDestination(icon: Icon(Icons.queue_music_outlined), label: '队列'),
                NavigationDestination(icon: Icon(Icons.settings_outlined), label: '设置'),
              ],
            )
          : null,
    );
  }

  Widget _buildGrid(List<Album> albums, PlaybackState playback, ThemeData theme) {
    return GridView.builder(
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
        return _WinAlbumCard(
          album: album, isPlaying: isCurrent && playback.isPlaying,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
        );
      },
    );
  }

  Widget _buildList(List<Album> albums, PlaybackState playback, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        final isCurrent = playback.currentTrack?.albumId == album.id;
        final artBytes = albumArtCache[album.id];
        return ListTile(
          leading: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
              color: theme.colorScheme.surface),
            child: artBytes != null && artBytes.isNotEmpty
                ? ClipRRect(borderRadius: BorderRadius.circular(4),
                    child: Image.memory(artBytes, fit: BoxFit.cover))
                : Icon(Icons.album_outlined, size: 22,
                    color: theme.colorScheme.onSurface.withOpacity(0.3)),
          ),
          title: Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: isCurrent ? theme.colorScheme.primary : null)),
          subtitle: Text('${album.artist} · ${album.trackCount}首',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
          trailing: isCurrent && playback.isPlaying
              ? Icon(Icons.equalizer, color: theme.colorScheme.primary) : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
        );
      },
    );
  }
}

class _WinNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _WinNavItem({required this.icon, required this.label, this.selected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: selected ? theme.colorScheme.primary.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Icon(icon, size: 18, color: selected ? theme.colorScheme.primary : null),
              const SizedBox(width: 12),
              Text(label, style: TextStyle(fontSize: 13, fontFamily: 'SegoeUI',
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? theme.colorScheme.primary : null)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _WinAlbumCard extends StatelessWidget {
  final Album album;
  final bool isPlaying;
  final VoidCallback onTap;

  const _WinAlbumCard({required this.album, required this.isPlaying, required this.onTap});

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
