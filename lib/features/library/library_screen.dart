import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/audio/audio_engine.dart';
import '../../core/audio/metadata_parser.dart';
import '../../core/models/album.dart';
import '../../core/models/track.dart';
import '../../core/services/cover_service.dart';
import '../../core/services/blacklist_service.dart';
import '../../shared/album_cover_image.dart';
import '../../shared/track_info.dart';

final albumsProvider = StateProvider<List<Album>>((ref) => []);
final scanningProvider = StateProvider<bool>((ref) => false);

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _initScan();
  }

  Future<void> _initScan() async {
    final granted = await Permission.audio.request().isGranted ||
        await Permission.storage.request().isGranted;
    if (!granted) {
      setState(() => _permissionDenied = true);
      return;
    }
    await _scanLibrary();
  }

  Future<void> _scanLibrary() async {
    ref.read(scanningProvider.notifier).state = true;
    try {
      ref.read(coverServiceProvider).clearMemoryCache();
      final blacklist = ref.read(blacklistProvider).blockedIds;
      final albums = await MusicScanner.scanLibrary(blacklist: blacklist);
      ref.read(albumsProvider.notifier).state = albums;
    } catch (e) {
      debugPrint('扫描失败: $e');
    }
    ref.read(scanningProvider.notifier).state = false;
  }

  @override
  Widget build(BuildContext context) {
    final albums = ref.watch(albumsProvider);
    final isScanning = ref.watch(scanningProvider);
    final playback = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('音乐库'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '重新扫描',
            onPressed: isScanning ? null : _scanLibrary,
          ),
        ],
      ),
      body: _buildBody(theme, albums, isScanning, playback),
    );
  }

  Widget _buildBody(ThemeData theme, List<Album> albums, bool isScanning, PlaybackState playback) {
    if (_permissionDenied) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
              const SizedBox(height: 16),
              Text('需要存储权限才能读取音乐', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async => await openAppSettings(),
                icon: const Icon(Icons.settings),
                label: const Text('打开设置授权'),
              ),
            ],
          ),
        ),
      );
    }

    if (isScanning) {
      return const Center(child: CircularProgressIndicator());
    }

    if (albums.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.music_off_outlined, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('未找到音乐文件', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('请将音乐文件放入设备存储后点击刷新', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _scanLibrary,
              icon: const Icon(Icons.refresh),
              label: const Text('重新扫描'),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.sizeOf(context).width > 900 ? 5
            : MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
        childAspectRatio: 0.75,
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
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album))),
        );
      },
    );
  }
}

class _AlbumCard extends ConsumerWidget {
  final Album album;
  final bool isPlaying;
  final VoidCallback onTap;

  const _AlbumCard({required this.album, required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AlbumCoverImage(
                albumId: album.id,
                albumTitle: album.title,
                artist: album.artist,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
              child: Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium),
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
                    child: Text(album.artist, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium),
                  ),
                  Text('${album.trackCount}首', style: theme.textTheme.labelSmall),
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
      appBar: AppBar(
        title: Text(album.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.block),
            tooltip: '屏蔽此专辑',
            onPressed: () => _confirmBlock(context, ref),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      width: 120, height: 120,
                      child: AlbumCoverImage(
                        albumId: album.id,
                        albumTitle: album.title,
                        artist: album.artist,
                        width: 120, height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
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
                        Text('${sortedTracks.length} 首曲目', style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => ref.read(playbackStateProvider.notifier).playAlbum(album),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('播放专辑'),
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
                leading: Text('${track.trackNumber}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isCurrent ? theme.colorScheme.primary : null)),
                title: Text(track.title, style: TextStyle(
                  color: isCurrent ? theme.colorScheme.primary : null,
                  fontWeight: isCurrent ? FontWeight.w600 : null)),
                subtitle: Text(_formatDuration(track.duration), style: theme.textTheme.bodyMedium),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.info_outline, size: 18), tooltip: '曲目信息',
                    onPressed: () => showTrackInfoDialog(context, track)),
                  if (isCurrent && playback.isPlaying)
                    Icon(Icons.equalizer, color: theme.colorScheme.primary),
                ]),
                onTap: () => ref.read(playbackStateProvider.notifier)
                    .playTrack(track, contextQueue: sortedTracks),
                onLongPress: () => showTrackInfoDialog(context, track),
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

  void _confirmBlock(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('屏蔽专辑'),
        content: Text('确定要屏蔽「${album.title}」吗？\n\n屏蔽后该专辑将不再显示在音乐库中，你可以在设置 → 已屏蔽专辑中恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(blacklistProvider).block(album.id);
              final blacklist = ref.read(blacklistProvider).blockedIds;
              ref.read(scanningProvider.notifier).state = true;
              final albums = await MusicScanner.scanLibrary(blacklist: blacklist);
              ref.read(albumsProvider.notifier).state = albums;
              ref.read(scanningProvider.notifier).state = false;
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('屏蔽'),
          ),
        ],
      ),
    );
  }
}
