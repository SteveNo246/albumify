import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../features/library/library_screen.dart';

/// WP8 Xbox Music Now Playing: full-screen album art (3/4), bottom control bar
class MetroNowPlayingScreen extends ConsumerStatefulWidget {
  const MetroNowPlayingScreen({super.key});

  @override
  ConsumerState<MetroNowPlayingScreen> createState() => _MetroNowPlayingScreenState();
}

class _MetroNowPlayingScreenState extends ConsumerState<MetroNowPlayingScreen> {
  Uint8List? _art;
  String? _albumId;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final controller = ref.read(playbackStateProvider.notifier);

    if (state.currentTrack == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text('暂无播放', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
        ),
      );
    }

    final track = state.currentTrack!;
    if (track.albumId != _albumId) {
      _albumId = track.albumId;
      _art = albumArtCache[track.albumId];
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Album art takes ~70% of screen
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _art != null && _art!.isNotEmpty
                    ? Image.memory(_art!, fit: BoxFit.contain)
                    : Container(
                        color: const Color(0xFF1D1D1D),
                        child: Icon(Icons.album_outlined, size: 120,
                          color: Colors.white.withOpacity(0.2))),
              ),
            ),
            // Track info + controls at bottom ~30%
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(track.title, style: const TextStyle(
                      fontFamily: 'SegoeUI', fontSize: 22, fontWeight: FontWeight.w300,
                      color: Colors.white),
                      maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text('${track.artist} — ${track.album}', style: TextStyle(
                      fontFamily: 'SegoeUI', fontSize: 14, fontWeight: FontWeight.w300,
                      color: Colors.white.withOpacity(0.7)),
                      maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    // Progress bar
                    Row(children: [
                      Text(_fmt(state.position), style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6))),
                      Expanded(child: SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: theme.colorScheme.primary,
                          inactiveTrackColor: Colors.white.withOpacity(0.2),
                          thumbColor: theme.colorScheme.primary,
                          trackHeight: 2,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                        ),
                        child: Slider(
                          value: state.duration.inMilliseconds > 0
                              ? (state.position.inMilliseconds / state.duration.inMilliseconds).clamp(0.0, 1.0) : 0.0,
                          onChanged: (v) {
                            if (state.duration.inMilliseconds > 0) {
                              controller.seek(Duration(milliseconds: (v * state.duration.inMilliseconds).round()));
                            }
                          },
                        ),
                      )),
                      Text(_fmt(state.duration), style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6))),
                    ]),
                    const SizedBox(height: 8),
                    // Control buttons - flat line icons
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      _MetroControlButton(
                        icon: state.loopMode == LoopMode.one ? Icons.repeat_one
                            : state.loopMode == LoopMode.all ? Icons.repeat : Icons.repeat_outlined,
                        active: state.loopMode != LoopMode.off,
                        onPressed: controller.cycleLoopMode),
                      _MetroControlButton(icon: Icons.skip_previous, onPressed: controller.previous),
                      _MetroControlButton(
                        icon: state.isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 42, onPressed: controller.togglePlayPause),
                      _MetroControlButton(icon: Icons.skip_next, onPressed: controller.next),
                      _MetroControlButton(
                        icon: Icons.shuffle,
                        active: state.shuffleModeEnabled,
                        onPressed: controller.toggleShuffle),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60);
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class _MetroControlButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final double size;
  final VoidCallback onPressed;

  const _MetroControlButton({required this.icon, this.active = false, this.size = 30, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: size, color: active ? Theme.of(context).colorScheme.primary : Colors.white),
      onPressed: onPressed,
      splashRadius: 24,
    );
  }
}
