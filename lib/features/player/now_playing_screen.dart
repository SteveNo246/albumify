import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/audio/audio_engine.dart';
import '../../shared/album_cover_image.dart';

class NowPlayingScreen extends ConsumerWidget {
  final bool embedded;
  const NowPlayingScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final controller = ref.read(playbackStateProvider.notifier);

    if (state.currentTrack == null) {
      return Scaffold(
        appBar: embedded ? null : AppBar(title: const Text('正在播放')),
        body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.music_note_outlined, size: 80, color: theme.colorScheme.onSurface.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text('暂无播放', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('选择一张专辑开始收听', style: theme.textTheme.bodyMedium),
        ])),
      );
    }

    final track = state.currentTrack!;

    return Scaffold(
      appBar: embedded ? null : AppBar(title: const Text('正在播放')),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final artSize = (availableWidth * 0.7).clamp(150.0, 350.0);
          final hPadding = availableWidth < 400 ? 12.0 : 24.0;
          final cardRadius = theme.cardTheme.shape is RoundedRectangleBorder
              ? (theme.cardTheme.shape as RoundedRectangleBorder).borderRadius.resolve(TextDirection.ltr).topLeft.x
              : 8.0;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(children: [
                  const Spacer(flex: 1),
                  Container(
                    width: artSize, height: artSize,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(cardRadius),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8))]),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(cardRadius),
                      child: AlbumCoverImage(
                        albumId: track.albumId,
                        albumTitle: track.album,
                        artist: track.artist,
                        width: artSize,
                        height: artSize,
                        fit: BoxFit.cover,
                        fallbackSize: 80,
                      ),
                    ),
                  ),
                  const Spacer(flex: 1),
                  Text(track.title, style: theme.textTheme.headlineMedium,
                    textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Text('${track.artist} — ${track.album}',
                    style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
                    textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 24),
                  Row(children: [
                    Text(_fmt(state.position), style: theme.textTheme.labelSmall),
                    Expanded(child: Slider(
                      value: state.duration.inMilliseconds > 0
                          ? (state.position.inMilliseconds / state.duration.inMilliseconds).clamp(0.0, 1.0) : 0.0,
                      onChanged: (v) {
                        if (state.duration.inMilliseconds > 0)
                          controller.seek(Duration(milliseconds: (v * state.duration.inMilliseconds).round()));
                      })),
                    Text(_fmt(state.duration), style: theme.textTheme.labelSmall),
                  ]),
                  const SizedBox(height: 12),
                  FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    IconButton(icon: Icon(
                      state.loopMode == LoopMode.one ? Icons.repeat_one : state.loopMode == LoopMode.all ? Icons.repeat : Icons.repeat_outlined,
                      color: state.loopMode != LoopMode.off ? theme.colorScheme.primary : null), onPressed: controller.cycleLoopMode),
                    const SizedBox(width: 4),
                    IconButton(icon: const Icon(Icons.skip_previous, size: 32), onPressed: controller.previous),
                    const SizedBox(width: 4),
                    IconButton.filled(
                      icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow, size: 32),
                      onPressed: controller.togglePlayPause,
                      style: IconButton.styleFrom(padding: const EdgeInsets.all(12))),
                    const SizedBox(width: 4),
                    IconButton(icon: const Icon(Icons.skip_next, size: 32), onPressed: controller.next),
                    const SizedBox(width: 4),
                    IconButton(icon: Icon(Icons.shuffle,
                      color: state.shuffleModeEnabled ? theme.colorScheme.primary : null), onPressed: controller.toggleShuffle),
                  ])),
                  const SizedBox(height: 12),
                  if (state.queue.isNotEmpty)
                    Text('${state.currentIndex + 1} / ${state.queue.length}', style: theme.textTheme.labelSmall),
                  const Spacer(flex: 1),
                ]),
              ),
            ),
          );
        }),
      ),
    );
  }

  String _fmt(Duration d) => '${d.inMinutes}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}
