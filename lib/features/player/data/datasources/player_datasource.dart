import '../../../library/domain/entities/song.dart';
import '../../domain/entities/player_state.dart';
import '../../domain/entities/repeat_mode.dart';

/// Mechanical glue to the audio engine, per ADR-002 isolation — all
/// `just_audio`/`audio_service` types stay behind this interface and its
/// implementation; the repository layer holds the actual business rules
/// (see `PlayerRepository`/`PlayerRepositoryImpl`).
abstract interface class PlayerDataSource {
  /// Emits a rebuilt [PlayerState] on every underlying engine event.
  Stream<PlayerState> get stateStream;

  /// Synchronous snapshot of the current state — used by the repository
  /// to make business-rule decisions (e.g. "is this the last song?")
  /// without awaiting a stream event first.
  PlayerState get currentState;

  Future<void> loadQueue(List<Song> queue, {int initialIndex});
  Future<void> play();
  Future<void> pause();

  /// Explicit stop — distinct from [pause] because the `player` spec's
  /// "Next at end of queue, repeat off" scenario requires playback to
  /// stop outright, which `just_audio`'s own `seekToNext()` does NOT do
  /// (it silently no-ops when there is no next item).
  Future<void> stop();

  Future<void> seekTo(Duration position);
  Future<void> seekToNext();
  Future<void> seekToPrevious();
  Future<void> setShuffleEnabled(bool enabled);
  Future<void> setRepeatMode(RepeatMode mode);
}
