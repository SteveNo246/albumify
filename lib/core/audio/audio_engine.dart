import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    Track? currentTrack,
    List<Track>? queue,
    int? currentIndex,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    LoopMode? loopMode,
    bool? shuffleModeEnabled,
  }) =>
      PlaybackState(
        currentTrack: currentTrack ?? this.currentTrack,
        queue: queue ?? this.queue,
        currentIndex: currentIndex ?? this.currentIndex,
        isPlaying: isPlaying ?? this.isPlaying,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        loopMode: loopMode ?? this.loopMode,
        shuffleModeEnabled: shuffleModeEnabled ?? this.shuffleModeEnabled,
      );
}

final playbackStateProvider = StateNotifierProvider<PlaybackController, PlaybackState>(
    (ref) => PlaybackController(ref));

class PlaybackController extends StateNotifier<PlaybackState> {
  final Ref _ref;

  PlaybackController(this._ref) : super(const PlaybackState()) {
    _init();
  }

  AudioPlayer get _player => _ref.read(audioPlayerProvider);

  Future<void> _init() async {
    _player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });
    _player.durationStream.listen((dur) {
      if (dur != null) state = state.copyWith(duration: dur);
    });
    _player.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
    });
    _player.currentIndexStream.listen((index) {
      if (index != null && index < state.queue.length) {
        state = state.copyWith(
          currentIndex: index,
          currentTrack: state.queue[index],
        );
      }
    });
    _player.loopModeStream.listen((mode) {
      state = state.copyWith(loopMode: mode);
    });
    _player.shuffleModeEnabledStream.listen((enabled) {
      state = state.copyWith(shuffleModeEnabled: enabled);
    });
  }

  Future<void> playAlbum(Album album) async {
    final sorted = album.sortedTracks;
    if (sorted.isEmpty) return;

    final sources = sorted
        .map((t) => AudioSource.uri(Uri.file(t.filePath), tag: t))
        .toList();

    await _player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      preload: true,
    );
    state = state.copyWith(
      queue: sorted,
      currentIndex: 0,
      currentTrack: sorted.first,
    );
    await _player.play();
  }

  Future<void> playTrack(Track track, {List<Track>? contextQueue}) async {
    final queue = contextQueue ?? [track];
    final index = queue.indexWhere((t) => t.id == track.id);

    final sources = queue
        .map((t) => AudioSource.uri(Uri.file(t.filePath), tag: t))
        .toList();

    await _player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: index >= 0 ? index : 0,
      preload: true,
    );
    state = state.copyWith(
      queue: queue,
      currentIndex: index >= 0 ? index : 0,
      currentTrack: track,
    );
    await _player.play();
  }

  Future<void> play() async => _player.play();
  Future<void> pause() async => _player.pause();

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> next() async => _player.seekToNext();
  Future<void> previous() async => _player.seekToPrevious();

  Future<void> seek(Duration position) async => _player.seek(position);

  Future<void> setLoopMode(LoopMode mode) async => _player.setLoopMode(mode);

  Future<void> toggleShuffle() async {
    await _player.setShuffleModeEnabled(!state.shuffleModeEnabled);
  }

  Future<void> cycleLoopMode() async {
    switch (state.loopMode) {
      case LoopMode.off:
        await setLoopMode(LoopMode.all);
        break;
      case LoopMode.all:
        await setLoopMode(LoopMode.one);
        break;
      case LoopMode.one:
        await setLoopMode(LoopMode.off);
        break;
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
