import 'package:flutter/material.dart';
import '../core/models/track.dart';

void showTrackInfoDialog(BuildContext context, Track track) {
  final fmt = (Duration d) => '${d.inMinutes}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
  showDialog(context: context, builder: (ctx) => AlertDialog(
    title: const Text('曲目信息'),
    content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _row('标题', track.title),
      _row('艺术家', track.artist),
      _row('专辑', track.album),
      _row('曲目号', '${track.trackNumber}'),
      _row('碟片号', '${track.discNumber}'),
      _row('时长', fmt(track.duration)),
      _row('年份', track.year > 0 ? '${track.year}' : '未知'),
      _row('流派', track.genre ?? '未知'),
      _row('文件路径', track.filePath),
    ])),
    actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭'))],
  ));
}

Widget _row(String label, String value) {
  return Padding(padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 70, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
    ]));
}

/// Shows all tracks by a given artist
class ArtistDetailScreen extends StatelessWidget {
  final String artist;
  final List tracks;

  const ArtistDetailScreen({super.key, required this.artist, required this.tracks});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = List.from(tracks)
      ..sort((a, b) => (a as Track).album.toLowerCase().compareTo((b as Track).album.toLowerCase()));

    return Scaffold(
      appBar: AppBar(title: Text(artist)),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: sorted.length,
        itemBuilder: (_, i) {
          final t = sorted[i];
          return ListTile(
            title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${t.album} · ${t.trackNumber}', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium),
            trailing: IconButton(icon: const Icon(Icons.info_outline, size: 18),
              onPressed: () => showTrackInfoDialog(context, t)),
            onLongPress: () => showTrackInfoDialog(context, t),
          );
        },
      ),
    );
  }
}
