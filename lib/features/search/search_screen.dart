import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/track.dart';
import '../library/library_screen.dart';
import '../../core/audio/audio_engine.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  List<Track> _results = [];

  void _search(String query) {
    if (query.isEmpty) { setState(() => _results = []); return; }
    final albums = ref.read(albumsProvider);
    final q = query.toLowerCase();
    final matches = <Track>[];
    for (final album in albums) {
      for (final track in album.tracks) {
        if (track.title.toLowerCase().contains(q) ||
            track.artist.toLowerCase().contains(q) ||
            track.album.toLowerCase().contains(q)) {
          matches.add(track);
        }
      }
    }
    setState(() => _results = matches);
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('搜索')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: '搜索曲目、艺术家、专辑...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear),
                      onPressed: () { _controller.clear(); _search(''); }) : null,
            ),
            onChanged: _search,
          ),
        ),
        Expanded(
          child: _results.isEmpty
              ? _controller.text.isNotEmpty
                  ? Center(child: Text('未找到结果', style: theme.textTheme.bodyLarge))
                  : Center(child: Text('输入关键词开始搜索', style: theme.textTheme.bodyMedium))
              : ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final track = _results[index];
                    return ListTile(
                      leading: CircleAvatar(backgroundColor: theme.colorScheme.surface,
                        child: Icon(Icons.music_note, size: 18,
                          color: theme.colorScheme.onSurface.withOpacity(0.5))),
                      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${track.artist} — ${track.album}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                      onTap: () {
                        final all = ref.read(albumsProvider).expand((a) => a.tracks).toList();
                        ref.read(playbackStateProvider.notifier).playTrack(track, contextQueue: all);
                      },
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
