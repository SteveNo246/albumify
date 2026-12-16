import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/audio/audio_engine.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final controller = ref.read(playbackStateProvider.notifier);

    if (state.currentTrack == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Now Playing')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.music_note, size: 80,
                color: theme.colorScheme.onSurface.withOpacity(0.2)),
              const SizedBox(height: 16),
              Text('No track playing', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Select an album to start listening', style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    final track = state.currentTrack!;

    return Scaffold(
      appBar: AppBar(title: const Text('Now Playing')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 1),
              // Album art placeholder
              Container(
                width: MediaQuery.sizeOf(context).width * 0.7,
                aspectRatio: 1,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(Icons.album, size: 80,
                  color: theme.colorScheme.onSurface.withOpacity(0.15)),
              ),
              const Spacer(flex: 1),
              // Track info
              Text(track.title,
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Text('${track.artist} — ${track.album}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6)),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
              const SizedBox(height: 32),
              // Seek bar
              Row(
                children: [
                  Text(_formatDuration(state.position), style: theme.textTheme.labelSmall),
                  Expanded(
                    child: Slider(
                      value: state.duration.inMilliseconds > 0
                          ? (state.position.inMilliseconds / state.duration.inMilliseconds)
                              .clamp(0.0, 1.0)
                          : 0.0,
                      onChanged: (v) {
                        if (state.duration.inMilliseconds > 0) {
                          controller.seek(Duration(
                            milliseconds: (v * state.duration.inMilliseconds).round()));
                        }
                      },
                    ),
                  ),
                  Text(_formatDuration(state.duration), style: theme.textTheme.labelSmall),
                ],
              ),
              const SizedBox(height: 16),
              // Playback controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      state.loopMode == LoopMode.one
                          ? Icons.repeat_one
                          : state.loopMode == LoopMode.all
                              ? Icons.repeat
                              : Icons.repeat_outlined,
                      color: state.loopMode != LoopMode.off
                          ? theme.colorScheme.primary
                          : null,
                    ),
                    onPressed: controller.cycleLoopMode,
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.skip_previous, size: 36),
                    onPressed: controller.previous,
                  ),
                  const SizedBox(width: 16),
                  IconButton.filled(
                    icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow, size: 40),
                    onPressed: controller.togglePlayPause,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(72, 72),
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.skip_next, size: 36),
                    onPressed: controller.next,
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: Icon(
                      Icons.shuffle,
                      color: state.shuffleModeEnabled
                          ? theme.colorScheme.primary
                          : null,
                    ),
                    onPressed: controller.toggleShuffle,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Queue position indicator
              if (state.queue.isNotEmpty)
                Text(
                  '${state.currentIndex + 1} / ${state.queue.length}',
                  style: theme.textTheme.labelSmall,
                ),
              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60);
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
