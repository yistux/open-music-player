import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../player/domain/entities/player_state.dart';
import '../../../player/presentation/providers/player_providers.dart';
import 'playlists_providers.dart';

part 'history_recorder_provider.g.dart';

/// Task 4.9 (folds in Phase 3's descoped history-recording wiring):
/// listens to [playerStateProvider] transitions and calls
/// `recordPlaybackUseCase` at most ONCE per song, the moment the spec's
/// qualifying threshold is first crossed — never on every state emission.
///
/// Must be watched eagerly from somewhere always-mounted (`main.dart`'s
/// `App`, same pattern as `audioFocusHandlerProvider`) — a keepAlive
/// provider nobody ever reads/watches is never constructed by Riverpod, so
/// this listener would silently never activate otherwise.
///
/// **Why the threshold math is duplicated here** (not reused from
/// `PlaylistsRepositoryImpl.recordPlayback`, which has the authoritative
/// copy): this change's scope explicitly excludes touching already-applied
/// Phase 1-3 files' logic. Calling `recordPlaybackUseCase` unconditionally
/// on every emission and relying on the repository's own no-op-below-
/// threshold behavior does NOT work here — once a song crosses the
/// threshold, every later emission (e.g. each position tick) would ALSO
/// satisfy "played >= threshold" and the repository would call
/// `recordHistoryEntry` again on each one, since that datasource method
/// "always records unconditionally once called" (per its own contract).
/// This listener needs its own crossing-detection to fire exactly once —
/// duplicating the pure threshold formula is the price of not touching
/// `playlists_repository_impl.dart`. If a future change touches that file
/// anyway, extracting this into a shared `PlaybackThreshold` helper would
/// be the natural follow-up cleanup.
@Riverpod(keepAlive: true)
void historyRecorder(Ref ref) {
  int? trackedSongId;
  var recordedForTrackedSong = false;

  ref.listen<AsyncValue<PlayerState>>(playerStateProvider, (previous, next) {
    final state = next.value;
    if (state == null) return;

    final song = state.currentSong;
    if (song == null) {
      // Queue emptied / nothing loaded (e.g. `PlayerState.initial()` on a
      // fresh app resume) — reset tracking so the next song starts clean.
      trackedSongId = null;
      recordedForTrackedSong = false;
      return;
    }

    if (song.id != trackedSongId) {
      // Track change (including the very first song of a session) —
      // start a fresh "not yet recorded" window for this song.
      trackedSongId = song.id;
      recordedForTrackedSong = false;
    }

    if (recordedForTrackedSong) return;

    if (!_qualifies(played: state.position, songDuration: song.duration)) {
      return;
    }

    recordedForTrackedSong = true;
    ref.read(recordPlaybackUseCaseProvider)(
      songId: song.id,
      played: state.position,
      songDuration: song.duration,
    );
  });
}

/// Same `min(50% of song duration, 30s)` formula as
/// `PlaylistsRepositoryImpl.recordPlayback` — see this file's top-level
/// doc comment for why it is duplicated rather than shared.
bool _qualifies({required Duration played, required Duration songDuration}) {
  final halfDuration = Duration(microseconds: songDuration.inMicroseconds ~/ 2);
  final threshold = halfDuration < const Duration(seconds: 30)
      ? halfDuration
      : const Duration(seconds: 30);
  return played >= threshold;
}
