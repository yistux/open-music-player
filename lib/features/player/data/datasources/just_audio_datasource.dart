import 'dart:async';

import 'package:audio_service/audio_service.dart' show MediaItem;
// `just_audio`'s own `PlayerState` class collides by name with the domain
// entity of the same name — hidden here since this file never needs
// just_audio's version (only `ProcessingState`/`LoopMode`/`AudioSource`
// etc., plus the live getters on `AudioPlayer` itself).
import 'package:just_audio/just_audio.dart' hide PlayerState;

import '../../../library/domain/entities/song.dart';
import '../../domain/entities/player_state.dart';
import '../../domain/entities/player_status.dart';
import '../../domain/entities/repeat_mode.dart';
import 'player_datasource.dart';

/// Isolates `just_audio` (and the `audio_service`/`just_audio_background`
/// metadata tagging needed for background playback — see design.md's
/// component diagram, which nests background-playback wiring under
/// `player`) to this single file, per ADR-002.
///
/// Deliberately does NOT register a custom `AudioServiceHandler`: this
/// project calls `JustAudioBackground.init()` once at startup (see
/// `audio_service_bootstrap.dart`), which installs its OWN internal
/// handler and swaps `JustAudioPlatform.instance` — every `AudioPlayer`
/// call below (play/pause/seek/setLoopMode/setShuffleModeEnabled) is
/// transparently mirrored to the notification/lockscreen MediaSession as
/// long as every loaded [AudioSource] carries a [MediaItem] `tag`, which
/// [loadQueue] does. Registering a second handler would conflict, since
/// `AudioService.init()` can only run once per process. This is a
/// deliberate deviation from task 2.5's literal "wire an
/// AudioServiceHandler class" wording — documented in tasks.md.
class JustAudioDataSource implements PlayerDataSource {
  JustAudioDataSource(this._player) {
    _subscriptions = [
      _player.playerStateStream.listen((_) => _emit()),
      _player.positionStream.listen((_) => _emit()),
      _player.currentIndexStream.listen((_) => _emit()),
      _player.loopModeStream.listen((_) => _emit()),
      _player.shuffleModeEnabledStream.listen((_) => _emit()),
    ];
  }

  /// Production entry point — constructs its own `just_audio` engine
  /// internally so callers (the `@riverpod` provider) never need to import
  /// `just_audio` themselves. Keeps the single-file isolation promised
  /// above real for player_providers.dart, not just in theory.
  JustAudioDataSource.live() : this(AudioPlayer());

  final AudioPlayer _player;
  late final List<StreamSubscription<dynamic>> _subscriptions;
  List<Song> _queue = const [];
  final _stateController = StreamController<PlayerState>.broadcast();

  @override
  Stream<PlayerState> get stateStream => _stateController.stream;

  @override
  PlayerState get currentState => _buildState();

  void _emit() {
    if (_stateController.isClosed) return;
    _stateController.add(_buildState());
  }

  PlayerState _buildState() {
    return PlayerState(
      queue: _queue,
      currentIndex: _player.currentIndex,
      status: _mapStatus(),
      position: _player.position,
      duration: _player.duration,
      shuffleEnabled: _player.shuffleModeEnabled,
      repeatMode: _mapRepeatModeFrom(_player.loopMode),
    );
  }

  PlayerStatus _mapStatus() {
    if (_player.playing) return PlayerStatus.playing;
    if (_player.processingState == ProcessingState.idle) {
      return PlayerStatus.stopped;
    }
    return PlayerStatus.paused;
  }

  @override
  Future<void> loadQueue(List<Song> queue, {int initialIndex = 0}) async {
    _queue = queue;
    await _player.setAudioSources(
      queue.map((song) => _toAudioSource(song)).toList(),
      initialIndex: initialIndex,
    );
    _emit();
  }

  AudioSource _toAudioSource(Song song) {
    return AudioSource.uri(
      Uri.parse(song.uri),
      tag: MediaItem(
        id: song.id.toString(),
        title: song.title,
        album: song.album,
        artist: song.artist,
        duration: song.duration,
      ),
    );
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seekTo(Duration position) => _player.seek(position);

  @override
  Future<void> seekToNext() => _player.seekToNext();

  @override
  Future<void> seekToPrevious() => _player.seekToPrevious();

  @override
  Future<void> setShuffleEnabled(bool enabled) async {
    // `shuffle()` reorders the underlying shuffle order (keeping the
    // current item in place); must be called before/with
    // `setShuffleModeEnabled(true)` so enabling shuffle mid-queue does
    // not interrupt the currently playing song, per the `player` spec's
    // "Enable shuffle mid-queue" scenario.
    if (enabled) {
      await _player.shuffle();
    }
    await _player.setShuffleModeEnabled(enabled);
  }

  @override
  Future<void> setRepeatMode(RepeatMode mode) =>
      _player.setLoopMode(_toLoopMode(mode));

  LoopMode _toLoopMode(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.off:
        return LoopMode.off;
      case RepeatMode.one:
        return LoopMode.one;
      case RepeatMode.all:
        return LoopMode.all;
    }
  }

  RepeatMode _mapRepeatModeFrom(LoopMode mode) {
    switch (mode) {
      case LoopMode.off:
        return RepeatMode.off;
      case LoopMode.one:
        return RepeatMode.one;
      case LoopMode.all:
        return RepeatMode.all;
    }
  }

  /// Releases engine resources and stream subscriptions. Not part of
  /// [PlayerDataSource] (which has no lifecycle concept) — called
  /// directly by whatever owns this instance (deferred to Phase 3's
  /// provider wiring, which controls the instance's lifetime).
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _stateController.close();
    await _player.dispose();
  }
}
