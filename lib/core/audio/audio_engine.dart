import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/track.dart';
import '../models/album.dart';

final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer(
    audioLoadConfiguration: const AudioLoadConfiguration(
      darwinLoadControl: DarwinLoadControl(),
      androidLoadControl: AndroidLoadControl(
        bufferForPlaybackDuration: Duration(milliseconds: 500),
        bufferForPlaybackAfterRebufferDuration: Duration(seconds: 2),
      ),
    ),
  );
  ref.onDispose(() => player.dispose());
  return player;
});

class PlaybackState {
  final Track? currentTrack;
  final List<Track> queue;
  final int currentIndex;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final LoopMode loopMode;
  final bool shuffleModeEnabled;

  const PlaybackState({
    this.currentTrack,
    this.queue = const [],
    this.currentIndex = 0,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.loopMode = LoopMode.off,
    this.shuffleModeEnabled = false,
  });

  PlaybackState copyWith({
    Track? currentTrack, List<Track>? queue, int? currentIndex,
    bool? isPlaying, Duration? position, Duration? duration,
    LoopMode? loopMode, bool? shuffleModeEnabled,
  }) => PlaybackState(
    currentTrack: currentTrack ?? this.currentTrack,
    queue: queue ?? this.queue, currentIndex: currentIndex ?? this.currentIndex,
    isPlaying: isPlaying ?? this.isPlaying, position: position ?? this.position,
    duration: duration ?? this.duration, loopMode: loopMode ?? this.loopMode,
    shuffleModeEnabled: shuffleModeEnabled ?? this.shuffleModeEnabled,
  );
}

final playbackStateProvider = StateNotifierProvider<PlaybackController, PlaybackState>(
    (ref) => PlaybackController(ref));

class PlaybackController extends StateNotifier<PlaybackState> {
  final Ref _ref;
  DateTime _lastSave = DateTime.now();

  PlaybackController(this._ref) : super(const PlaybackState()) {
    _init();
    _restoreState();
  }

  AudioPlayer get _player => _ref.read(audioPlayerProvider);

  Future<void> _init() async {
    _player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
      // Save every 5 seconds
      if (DateTime.now().difference(_lastSave).inSeconds >= 5) {
        _saveState();
        _lastSave = DateTime.now();
      }
    });
    _player.durationStream.listen((dur) {
      if (dur != null) state = state.copyWith(duration: dur);
    });
    _player.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
      _saveState();
    });
    _player.currentIndexStream.listen((index) {
      if (index != null && index < state.queue.length) {
        state = state.copyWith(currentIndex: index, currentTrack: state.queue[index]);
        _saveState();
      }
    });
    _player.loopModeStream.listen((mode) {
      state = state.copyWith(loopMode: mode);
    });
    _player.shuffleModeEnabledStream.listen((enabled) {
      state = state.copyWith(shuffleModeEnabled: enabled);
    });
    // Save on app lifecycle changes
    WidgetsBinding.instance.addObserver(_LifecycleObserver(this));
  }

  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = <String, dynamic>{
        'position_ms': state.position.inMilliseconds,
        'current_index': state.currentIndex,
        'loop_mode': state.loopMode.index,
        'shuffle': state.shuffleModeEnabled,
        'queue': state.queue.map((t) => t.toMap()).toList(),
      };
      await prefs.setString('playback_state', jsonEncode(data));
    } catch (_) {}
  }

  Future<void> _restoreState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('playback_state');
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final queueMaps = (data['queue'] as List).cast<Map<String, dynamic>>();
      final restoredQueue = queueMaps.map((m) => Track.fromMap(m)).toList();
      if (restoredQueue.isEmpty) return;

      final index = (data['current_index'] as int?)?.clamp(0, restoredQueue.length - 1) ?? 0;
      final posMs = data['position_ms'] as int? ?? 0;

      final sources = restoredQueue
          .map((t) => AudioSource.uri(Uri.file(t.filePath), tag: t))
          .toList();

      await _player.setAudioSource(
        ConcatenatingAudioSource(children: sources),
        initialIndex: index,
        initialPosition: Duration(milliseconds: posMs),
        preload: false,
      );

      state = state.copyWith(
        queue: restoredQueue,
        currentIndex: index,
        currentTrack: restoredQueue[index],
        position: Duration(milliseconds: posMs),
        loopMode: LoopMode.values[data['loop_mode'] as int? ?? 0],
        shuffleModeEnabled: data['shuffle'] as bool? ?? false,
        isPlaying: false, // Don't auto-resume
      );
    } catch (e) {
      debugPrint('恢复播放状态失败: $e');
    }
  }

  Future<void> playAlbum(Album album) async {
    final sorted = album.sortedTracks;
    if (sorted.isEmpty) return;
    final sources = sorted.map((t) => AudioSource.uri(Uri.file(t.filePath), tag: t)).toList();
    await _player.setAudioSource(ConcatenatingAudioSource(children: sources), preload: true);
    state = state.copyWith(queue: sorted, currentIndex: 0, currentTrack: sorted.first);
    await _player.play();
  }

  Future<void> playTrack(Track track, {List<Track>? contextQueue}) async {
    final queue = contextQueue ?? [track];
    final index = queue.indexWhere((t) => t.id == track.id);
    final sources = queue.map((t) => AudioSource.uri(Uri.file(t.filePath), tag: t)).toList();
    await _player.setAudioSource(ConcatenatingAudioSource(children: sources),
      initialIndex: index >= 0 ? index : 0, preload: true);
    state = state.copyWith(queue: queue, currentIndex: index >= 0 ? index : 0, currentTrack: track);
    await _player.play();
  }

  Future<void> play() async => _player.play();
  Future<void> pause() async { await _player.pause(); _saveState(); }
  Future<void> togglePlayPause() async { state.isPlaying ? await pause() : await play(); }
  Future<void> next() async => _player.seekToNext();
  Future<void> previous() async => _player.seekToPrevious();
  Future<void> seek(Duration position) async => _player.seek(position);
  Future<void> setLoopMode(LoopMode mode) async => _player.setLoopMode(mode);
  Future<void> toggleShuffle() async => _player.setShuffleModeEnabled(!state.shuffleModeEnabled);
  Future<void> cycleLoopMode() async {
    switch (state.loopMode) {
      case LoopMode.off: await setLoopMode(LoopMode.all); break;
      case LoopMode.all: await setLoopMode(LoopMode.one); break;
      case LoopMode.one: await setLoopMode(LoopMode.off); break;
    }
  }

  @override
  void dispose() { _saveState(); _player.dispose(); super.dispose(); }
}

class _LifecycleObserver extends WidgetsBindingObserver {
  final PlaybackController controller;
  _LifecycleObserver(this.controller);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      controller._saveState();
    }
  }
}
