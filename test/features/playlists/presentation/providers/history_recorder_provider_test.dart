import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/player/domain/entities/player_state.dart';
import 'package:open_music_player/features/player/domain/entities/player_status.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/domain/usecases/record_playback_usecase.dart';
import 'package:open_music_player/features/playlists/presentation/providers/history_recorder_provider.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';

class MockPlaylistsRepository extends Mock implements PlaylistsRepository {}

void main() {
  late MockPlaylistsRepository repository;
  late StreamController<PlayerState> stateController;
  late ProviderContainer container;

  const songA = Song(
    id: 1,
    title: 'Song A',
    artist: 'Artist',
    album: null,
    albumId: null,
    duration: Duration(seconds: 60), // threshold = 30s (cap)
    uri: 'content://media/external/audio/media/1',
    filePath: '/music/a.mp3',
  );
  const songB = Song(
    id: 2,
    title: 'Song B',
    artist: 'Artist',
    album: null,
    albumId: null,
    duration: Duration(seconds: 20), // threshold = 10s (50%)
    uri: 'content://media/external/audio/media/2',
    filePath: '/music/b.mp3',
  );

  PlayerState stateWith({required Song song, required Duration position}) =>
      PlayerState(
        queue: [song],
        currentIndex: 0,
        status: PlayerStatus.playing,
        position: position,
        duration: song.duration,
        shuffleEnabled: false,
        repeatMode: RepeatMode.off,
      );

  setUpAll(() {
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    repository = MockPlaylistsRepository();
    when(
      () => repository.recordPlayback(
        songId: any(named: 'songId'),
        played: any(named: 'played'),
        songDuration: any(named: 'songDuration'),
      ),
    ).thenAnswer((_) async {});

    stateController = StreamController<PlayerState>.broadcast();
    container = ProviderContainer(
      overrides: [
        playerStateProvider.overrideWith((ref) => stateController.stream),
        recordPlaybackUseCaseProvider.overrideWithValue(
          RecordPlaybackUseCase(repository),
        ),
      ],
    );
    // Eagerly activates the listener, same as main.dart's
    // `ref.watch(historyRecorderProvider)` — a keepAlive provider nobody
    // reads is never constructed by Riverpod.
    container.read(historyRecorderProvider);
    // `container.read(...)` alone builds the provider (running its
    // `ref.listen(playerStateProvider, ...)` registration once) but does
    // NOT keep Riverpod's internal notification pump active afterwards —
    // confirmed by instrumenting `historyRecorder`'s build and listener
    // callback with prints: the build ran, the `ProviderSubscription` came
    // back `active: true`, yet the callback never fired on later
    // `stateController.add(...)` calls. In the real app this pump is kept
    // running by `App`'s `ConsumerWidget.build` calling
    // `ref.watch(historyRecorderProvider)` — a widget's `ref.watch` holds a
    // live, continuously-driven subscription for the widget's whole
    // lifetime. A bare `ProviderContainer` in a test has no such widget, so
    // it needs an equivalent persistent listener of its own, or downstream
    // notifications are silently never delivered. This no-op `container
    // .listen` is that stand-in — NOT a timing/attach-order workaround.
    container.listen<AsyncValue<PlayerState>>(playerStateProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await stateController.close();
  });

  test('does not record before the qualifying threshold is crossed', () async {
    stateController.add(
      stateWith(song: songA, position: const Duration(seconds: 5)),
    );
    await Future<void>.delayed(Duration.zero);

    verifyNever(
      () => repository.recordPlayback(
        songId: any(named: 'songId'),
        played: any(named: 'played'),
        songDuration: any(named: 'songDuration'),
      ),
    );
  });

  test('records exactly once at the moment the threshold is first crossed, '
      'not again on later ticks of the same song', () async {
    // Below threshold (30s cap for a 60s song).
    stateController.add(
      stateWith(song: songA, position: const Duration(seconds: 20)),
    );
    await Future<void>.delayed(Duration.zero);
    verifyNever(
      () => repository.recordPlayback(
        songId: any(named: 'songId'),
        played: any(named: 'played'),
        songDuration: any(named: 'songDuration'),
      ),
    );

    // Crosses the threshold.
    stateController.add(
      stateWith(song: songA, position: const Duration(seconds: 30)),
    );
    await Future<void>.delayed(Duration.zero);
    verify(
      () => repository.recordPlayback(
        songId: 1,
        played: const Duration(seconds: 30),
        songDuration: const Duration(seconds: 60),
      ),
    ).called(1);

    // Further position ticks on the SAME song must NOT record again.
    stateController.add(
      stateWith(song: songA, position: const Duration(seconds: 45)),
    );
    stateController.add(
      stateWith(song: songA, position: const Duration(seconds: 59)),
    );
    await Future<void>.delayed(Duration.zero);

    // `verify(...).called(1)` above already claimed/consumed that one
    // matching call — mocktail excludes already-verified invocations
    // from later `verify` matches. So "still exactly one call total" is
    // asserted as "no further, still-unverified call exists", not by
    // re-counting from zero.
    verifyNever(
      () => repository.recordPlayback(
        songId: any(named: 'songId'),
        played: any(named: 'played'),
        songDuration: any(named: 'songDuration'),
      ),
    );
  });

  test(
    'tracks a new song independently after a track change, each qualifying once',
    () async {
      // Song A crosses its threshold.
      stateController.add(
        stateWith(song: songA, position: const Duration(seconds: 30)),
      );
      await Future<void>.delayed(Duration.zero);
      verify(
        () => repository.recordPlayback(
          songId: 1,
          played: any(named: 'played'),
          songDuration: any(named: 'songDuration'),
        ),
      ).called(1);

      // Track change to song B — starts a fresh, unrecorded window even
      // though the raw `position` value momentarily looks "high" relative
      // to song B's own (shorter) duration/threshold.
      stateController.add(
        stateWith(song: songB, position: const Duration(seconds: 5)),
      );
      await Future<void>.delayed(Duration.zero);
      verifyNever(
        () => repository.recordPlayback(
          songId: 2,
          played: any(named: 'played'),
          songDuration: any(named: 'songDuration'),
        ),
      );

      // Song B crosses its own (10s) threshold.
      stateController.add(
        stateWith(song: songB, position: const Duration(seconds: 10)),
      );
      await Future<void>.delayed(Duration.zero);
      verify(
        () => repository.recordPlayback(
          songId: 2,
          played: const Duration(seconds: 10),
          songDuration: const Duration(seconds: 20),
        ),
      ).called(1);
    },
  );

  test(
    'a null currentSong (empty/cleared queue) resets tracking without recording',
    () async {
      stateController.add(
        stateWith(song: songA, position: const Duration(seconds: 30)),
      );
      await Future<void>.delayed(Duration.zero);
      verify(
        () => repository.recordPlayback(
          songId: 1,
          played: any(named: 'played'),
          songDuration: any(named: 'songDuration'),
        ),
      ).called(1);

      // Queue cleared.
      stateController.add(const PlayerState.initial());
      await Future<void>.delayed(Duration.zero);

      // Same song loaded again later must be treated as a fresh window
      // (not silently skipped as "already recorded").
      stateController.add(
        stateWith(song: songA, position: const Duration(seconds: 30)),
      );
      await Future<void>.delayed(Duration.zero);

      // The pre-clear call was already claimed by the first `verify(...)`
      // above (mocktail excludes already-verified invocations from later
      // matches), so this second check asserting `.called(1)` is really
      // proving a SECOND, independent call happened post-clear — i.e. two
      // calls total across the full test, not a re-count of the first.
      verify(
        () => repository.recordPlayback(
          songId: 1,
          played: any(named: 'played'),
          songDuration: any(named: 'songDuration'),
        ),
      ).called(1); // the post-clear call (once before + once after = 2 total)
    },
  );
}
