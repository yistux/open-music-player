import '../../../library/domain/entities/song.dart';
import '../../domain/entities/player_state.dart';
import '../../domain/entities/repeat_mode.dart';
import '../../domain/repositories/player_repository.dart';
import '../datasources/player_datasource.dart';

/// Holds every engine-agnostic business rule the `player` spec mandates;
/// [PlayerDataSource] stays mechanical glue to the audio engine. See
/// design.md's Testing Strategy — this split keeps these rules
/// unit-testable against a mocked datasource, without a real engine.
class PlayerRepositoryImpl implements PlayerRepository {
  PlayerRepositoryImpl(this._dataSource);

  final PlayerDataSource _dataSource;

  /// The "restart vs. skip to previous" threshold for [previous], per the
  /// `player` spec's "Previous near start of a track" scenario — the
  /// spec leaves the exact value as an implementation detail as long as
  /// it's deterministic and documented. 3 seconds, chosen here.
  static const _previousRestartThreshold = Duration(seconds: 3);

  @override
  Stream<PlayerState> get stateStream => _dataSource.stateStream;

  @override
  Future<void> loadQueue(List<Song> queue, {int initialIndex = 0}) {
    if (queue.isEmpty) return Future.value();
    return _dataSource.loadQueue(queue, initialIndex: initialIndex);
  }

  @override
  Future<void> play() {
    // Per the "Empty Queue" requirement: play MUST be ignored (no-op),
    // not an error, when the queue is empty.
    if (_dataSource.currentState.queue.isEmpty) return Future.value();
    return _dataSource.play();
  }

  @override
  Future<void> pause() => _dataSource.pause();

  @override
  Future<void> next() {
    final state = _dataSource.currentState;
    // `currentIndex` is null in the brief transient window right after
    // `loadQueue` and before the engine emits its first index — calling
    // `seekToNext()` in that state is undefined behavior on some
    // platforms (observed as the same track reloading instead of
    // advancing). Treat "no current index yet" as a no-op.
    if (state.currentIndex == null) return Future.value();

    final isLastSong = state.currentIndex == state.queue.length - 1;

    if (isLastSong && state.repeatMode != RepeatMode.all) {
      // `just_audio`'s own `seekToNext()` silently no-ops here (there is
      // no next item), which would leave the last song still playing.
      // The spec requires an explicit stop, so call it directly.
      return _dataSource.stop();
    }

    return _dataSource.seekToNext();
  }

  @override
  Future<void> previous() {
    final state = _dataSource.currentState;
    final isFirstSong = state.currentIndex == 0;

    if (isFirstSong || state.position >= _previousRestartThreshold) {
      return _dataSource.seekTo(Duration.zero);
    }

    return _dataSource.seekToPrevious();
  }

  @override
  Future<void> seek(Duration position) {
    final duration = _dataSource.currentState.duration;
    var target = position;
    if (target < Duration.zero) {
      target = Duration.zero;
    } else if (duration != null && target > duration) {
      // Clamp rather than error, per the "Seek out of bounds" scenario.
      target = duration;
    }
    return _dataSource.seekTo(target);
  }

  @override
  Future<void> setShuffleEnabled(bool enabled) =>
      _dataSource.setShuffleEnabled(enabled);

  @override
  Future<void> setRepeatMode(RepeatMode mode) =>
      _dataSource.setRepeatMode(mode);
}
