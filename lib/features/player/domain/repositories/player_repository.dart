import '../../../library/domain/entities/song.dart';
import '../entities/player_state.dart';
import '../entities/repeat_mode.dart';

/// Engine-agnostic playback control, per the `player` spec.
///
/// Implementations hold all the business rules the spec mandates (seek
/// clamping, empty-queue no-op, end-of-queue stop-vs-wrap, previous-track
/// restart-vs-skip threshold) — the underlying audio engine datasource is
/// kept to mechanical glue only, so these rules stay unit-testable without
/// a real audio engine.
abstract interface class PlayerRepository {
  /// Emits a new [PlayerState] on every playback event (position tick,
  /// status change, track change, shuffle/repeat toggle).
  Stream<PlayerState> get stateStream;

  /// Replaces the queue and starts loading [initialIndex] (without
  /// necessarily starting playback — call [play] explicitly).
  ///
  /// No-ops if [queue] is empty.
  Future<void> loadQueue(List<Song> queue, {int initialIndex});

  /// No-ops if the queue is empty, per the `player` spec's "Empty Queue"
  /// requirement.
  Future<void> play();

  Future<void> pause();

  /// At the last song with repeat mode "off": stops playback and does NOT
  /// wrap. At the last song with repeat mode "all": wraps to the first
  /// song. Otherwise: advances to the next song.
  Future<void> next();

  /// Within the first 3 seconds of the current song (and not the first
  /// song in the queue): goes to the previous song. Otherwise: restarts
  /// the current song from 00:00.
  Future<void> previous();

  /// Clamps [position] to the current song's duration rather than
  /// erroring, per the `player` spec's "Seek out of bounds" scenario.
  Future<void> seek(Duration position);

  /// Per the `player` spec's "Enable shuffle mid-queue" scenario: does
  /// NOT interrupt the currently playing song.
  Future<void> setShuffleEnabled(bool enabled);

  Future<void> setRepeatMode(RepeatMode mode);
}
