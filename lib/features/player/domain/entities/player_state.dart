import '../../../library/domain/entities/song.dart';
import 'player_status.dart';
import 'repeat_mode.dart';

/// A full snapshot of playback state, rebuilt by the datasource from the
/// audio engine's live state on every relevant event (position tick,
/// status change, index change, shuffle/repeat toggle).
class PlayerState {
  const PlayerState({
    required this.queue,
    required this.currentIndex,
    required this.status,
    required this.position,
    required this.duration,
    required this.shuffleEnabled,
    required this.repeatMode,
  });

  /// The empty, freshly-constructed snapshot a player with no loaded queue
  /// reports — also what satisfies the `background-playback` spec's
  /// "lost-session detection on app resume" requirement structurally: a
  /// resumed app with no active native session naturally reports this.
  const PlayerState.initial()
    : queue = const [],
      currentIndex = null,
      status = PlayerStatus.stopped,
      position = Duration.zero,
      duration = null,
      shuffleEnabled = false,
      repeatMode = RepeatMode.off;

  final List<Song> queue;

  /// Index into [queue] of the currently loaded song, or null if nothing
  /// is loaded.
  final int? currentIndex;

  final PlayerStatus status;
  final Duration position;

  /// Duration of the currently loaded song, or null if unknown/nothing
  /// loaded.
  final Duration? duration;

  final bool shuffleEnabled;
  final RepeatMode repeatMode;

  Song? get currentSong => currentIndex != null && currentIndex! < queue.length
      ? queue[currentIndex!]
      : null;
}
