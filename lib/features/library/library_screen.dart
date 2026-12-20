import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/audio/audio_engine.dart';
import '../../core/audio/metadata_parser.dart';
import '../../core/models/album.dart';
import '../../core/models/track.dart';

final albumsProvider = StateProvider<List<Album>>((ref) => []);
final scanningProvider = StateProvider<bool>((ref) => false);

// Cache album artwork by album key
final albumArtCache = <String, Uint8List?>{};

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
      albumArtCache.clear();
      final albums = await MusicScanner.scanLibrary();
      ref.read(albumsProvider.notifier).state = albums;
      // Preload artwork for visible albums (first 20)
      _preloadArt(albums.take(20).toList());
    } catch (e) {
      debugPrint('扫描失败: $e');
    }
    ref.read(scanningProvider.notifier).state = false;
  }

  Future<void> _preloadArt(List<Album> albums) async {
    for (final album in albums) {
      if (!albumArtCache.containsKey(album.id)) {
        final art = await MusicScanner.getAlbumArtByFirstSong(album.id);
        albumArtCache[album.id] = art;
      }
    }
    if (mounted) setState(() {});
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

class _AlbumCard extends StatelessWidget {
  final Album album;
  final bool isPlaying;
  final VoidCallback onTap;

  const _AlbumCard({required this.album, required this.isPlaying, required this.onTap});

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
                    : Center(
                        child: Icon(Icons.album_outlined, size: 48,
                          color: theme.colorScheme.onSurface.withOpacity(0.2)),
                      ),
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

class AlbumDetailScreen extends ConsumerStatefulWidget {
  final Album album;
  const AlbumDetailScreen({super.key, required this.album});

  @override
  ConsumerState<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends ConsumerState<AlbumDetailScreen> {
  Uint8List? _artBytes;

  @override
  void initState() {
    super.initState();
    _artBytes = albumArtCache[widget.album.id];
    if (_artBytes == null) {
      MusicScanner.getAlbumArtByFirstSong(widget.album.id).then((art) {
        if (art != null && art.isNotEmpty) {
          albumArtCache[widget.album.id] = art;
          if (mounted) setState(() => _artBytes = art);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortedTracks = widget.album.sortedTracks;
    final playback = ref.watch(playbackStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text(widget.album.title)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _artBytes != null && _artBytes!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.memory(_artBytes!, fit: BoxFit.cover))
                        : Icon(Icons.album_outlined, size: 48,
                            color: theme.colorScheme.onSurface.withOpacity(0.2)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.album.title, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text(widget.album.artist, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('${sortedTracks.length} 首曲目', style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => ref.read(playbackStateProvider.notifier).playAlbum(widget.album),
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
                    onPressed: () => _showTrackInfo(context, track)),
                  if (isCurrent && playback.isPlaying)
                    Icon(Icons.equalizer, color: theme.colorScheme.primary),
                ]),
                onTap: () => ref.read(playbackStateProvider.notifier)
                    .playTrack(track, contextQueue: sortedTracks),
                onLongPress: () => _showTrackInfo(context, track),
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

  void _showTrackInfo(BuildContext context, Track track) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('曲目信息'),
      content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _infoRow('标题', track.title),
        _infoRow('艺术家', track.artist),
        _infoRow('专辑', track.album),
        _infoRow('曲目号', '${track.trackNumber}'),
        _infoRow('碟片号', '${track.discNumber}'),
        _infoRow('时长', _formatDuration(track.duration)),
        _infoRow('年份', track.year > 0 ? '${track.year}' : '未知'),
        _infoRow('流派', track.genre ?? '未知'),
        _infoRow('文件路径', track.filePath),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭'))],
    ));
  }

  Widget _infoRow(String label, String value) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 70, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
      ]));
  }
}
