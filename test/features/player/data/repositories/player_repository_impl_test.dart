import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/player/data/datasources/player_datasource.dart';
import 'package:open_music_player/features/player/data/repositories/player_repository_impl.dart';
import 'package:open_music_player/features/player/domain/entities/player_state.dart';
import 'package:open_music_player/features/player/domain/entities/player_status.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';

class MockPlayerDataSource extends Mock implements PlayerDataSource {}

void main() {
  late MockPlayerDataSource dataSource;
  late PlayerRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(RepeatMode.off);
  });

  setUp(() {
    dataSource = MockPlayerDataSource();
    repository = PlayerRepositoryImpl(dataSource);
    // Default stubs most tests don't care about.
    when(() => dataSource.stop()).thenAnswer((_) async {});
    when(() => dataSource.seekTo(any())).thenAnswer((_) async {});
    when(() => dataSource.seekToNext()).thenAnswer((_) async {});
    when(() => dataSource.seekToPrevious()).thenAnswer((_) async {});
    when(() => dataSource.play()).thenAnswer((_) async {});
    when(
      () =>
          dataSource.loadQueue(any(), initialIndex: any(named: 'initialIndex')),
    ).thenAnswer((_) async {});
  });

  Song song(int id) => Song(
    id: id,
    title: 'Song $id',
    artist: 'Artist',
    album: null,
    albumId: null,
    duration: const Duration(minutes: 3),
    uri: 'content://media/external/audio/media/$id',
    filePath: '/music/track$id.mp3',
  );

  PlayerState stateOf({
    required List<Song> queue,
    int? currentIndex,
    Duration position = Duration.zero,
    Duration? duration,
    RepeatMode repeatMode = RepeatMode.off,
    bool shuffleEnabled = false,
    PlayerStatus status = PlayerStatus.playing,
  }) => PlayerState(
    queue: queue,
    currentIndex: currentIndex,
    status: status,
    position: position,
    duration: duration,
    shuffleEnabled: shuffleEnabled,
    repeatMode: repeatMode,
  );

  group('loadQueue', () {
    test('no-ops when queue is empty', () async {
      await repository.loadQueue(const []);
      verifyNever(
        () => dataSource.loadQueue(
          any(),
          initialIndex: any(named: 'initialIndex'),
        ),
      );
    });

    test('delegates to datasource when queue is non-empty', () async {
      final queue = [song(1), song(2)];
      await repository.loadQueue(queue, initialIndex: 1);
      verify(() => dataSource.loadQueue(queue, initialIndex: 1)).called(1);
    });
  });

  group('play', () {
    test('no-ops when the current queue is empty', () async {
      when(() => dataSource.currentState).thenReturn(stateOf(queue: const []));

      await repository.play();

      verifyNever(() => dataSource.play());
    });

    test('delegates to datasource when the queue is non-empty', () async {
      when(
        () => dataSource.currentState,
      ).thenReturn(stateOf(queue: [song(1)], currentIndex: 0));

      await repository.play();

      verify(() => dataSource.play()).called(1);
    });
  });

  group('next', () {
    test('last song + repeat off -> stops instead of wrapping', () async {
      when(() => dataSource.currentState).thenReturn(
        stateOf(
          queue: [song(1), song(2)],
          currentIndex: 1,
          // Spelled out to contrast directly with the "repeat all" test
          // case right below, though it matches the helper's own default.
          // ignore: avoid_redundant_argument_values
          repeatMode: RepeatMode.off,
        ),
      );

      await repository.next();

      verify(() => dataSource.stop()).called(1);
      verifyNever(() => dataSource.seekToNext());
    });

    test('last song + repeat all -> wraps via seekToNext', () async {
      when(() => dataSource.currentState).thenReturn(
        stateOf(
          queue: [song(1), song(2)],
          currentIndex: 1,
          repeatMode: RepeatMode.all,
        ),
      );

      await repository.next();

      verify(() => dataSource.seekToNext()).called(1);
      verifyNever(() => dataSource.stop());
    });

    test(
      'not the last song -> advances via seekToNext regardless of repeat mode',
      () async {
        when(() => dataSource.currentState).thenReturn(
          stateOf(
            queue: [song(1), song(2), song(3)],
            currentIndex: 0,
            // Spelled out since this test's whole point is that repeat
            // mode is irrelevant when not on the last song (matches the
            // helper's own default).
            // ignore: avoid_redundant_argument_values
            repeatMode: RepeatMode.off,
          ),
        );

        await repository.next();

        verify(() => dataSource.seekToNext()).called(1);
        verifyNever(() => dataSource.stop());
      },
    );
  });

  group('previous', () {
    test('first song -> restarts from zero, never skips to previous', () async {
      when(() => dataSource.currentState).thenReturn(
        stateOf(
          queue: [song(1), song(2)],
          currentIndex: 0,
          position: const Duration(seconds: 10),
        ),
      );

      await repository.previous();

      verify(() => dataSource.seekTo(Duration.zero)).called(1);
      verifyNever(() => dataSource.seekToPrevious());
    });

    test(
      'within the first 3s of the track (not first song) -> skips to previous song',
      () async {
        when(() => dataSource.currentState).thenReturn(
          stateOf(
            queue: [song(1), song(2)],
            currentIndex: 1,
            position: const Duration(seconds: 2),
          ),
        );

        await repository.previous();

        verify(() => dataSource.seekToPrevious()).called(1);
        verifyNever(() => dataSource.seekTo(any()));
      },
    );

    test(
      'at exactly the 3s threshold -> restarts from zero (boundary belongs to "beyond")',
      () async {
        when(() => dataSource.currentState).thenReturn(
          stateOf(
            queue: [song(1), song(2)],
            currentIndex: 1,
            position: const Duration(seconds: 3),
          ),
        );

        await repository.previous();

        verify(() => dataSource.seekTo(Duration.zero)).called(1);
      },
    );

    test(
      'beyond the 3s threshold (not first song) -> restarts current song from zero',
      () async {
        when(() => dataSource.currentState).thenReturn(
          stateOf(
            queue: [song(1), song(2)],
            currentIndex: 1,
            position: const Duration(seconds: 4),
          ),
        );

        await repository.previous();

        verify(() => dataSource.seekTo(Duration.zero)).called(1);
        verifyNever(() => dataSource.seekToPrevious());
      },
    );
  });

  group('seek', () {
    test('clamps negative positions to zero', () async {
      when(() => dataSource.currentState).thenReturn(
        stateOf(
          queue: [song(1)],
          currentIndex: 0,
          duration: const Duration(minutes: 3),
        ),
      );

      await repository.seek(const Duration(seconds: -5));

      verify(() => dataSource.seekTo(Duration.zero)).called(1);
    });

    test('clamps positions beyond the song duration', () async {
      const duration = Duration(minutes: 3);
      when(() => dataSource.currentState).thenReturn(
        stateOf(queue: [song(1)], currentIndex: 0, duration: duration),
      );

      await repository.seek(const Duration(minutes: 10));

      verify(() => dataSource.seekTo(duration)).called(1);
    });

    test('passes through in-bounds positions unchanged', () async {
      when(() => dataSource.currentState).thenReturn(
        stateOf(
          queue: [song(1)],
          currentIndex: 0,
          duration: const Duration(minutes: 3),
        ),
      );

      await repository.seek(const Duration(seconds: 30));

      verify(() => dataSource.seekTo(const Duration(seconds: 30))).called(1);
    });

    test(
      'does not clamp against duration when duration is unknown (null)',
      () async {
        when(() => dataSource.currentState).thenReturn(
          // `duration: null` is exactly the scenario this test exercises,
          // spelled out explicitly though it matches the helper's default.
          // ignore: avoid_redundant_argument_values
          stateOf(queue: [song(1)], currentIndex: 0, duration: null),
        );

        await repository.seek(const Duration(minutes: 10));

        verify(() => dataSource.seekTo(const Duration(minutes: 10))).called(1);
      },
    );
  });

  group('setShuffleEnabled / setRepeatMode', () {
    test('setShuffleEnabled delegates to the datasource', () async {
      when(() => dataSource.setShuffleEnabled(any())).thenAnswer((_) async {});

      await repository.setShuffleEnabled(true);

      verify(() => dataSource.setShuffleEnabled(true)).called(1);
    });

    test('setRepeatMode delegates to the datasource', () async {
      when(() => dataSource.setRepeatMode(any())).thenAnswer((_) async {});

      await repository.setRepeatMode(RepeatMode.one);

      verify(() => dataSource.setRepeatMode(RepeatMode.one)).called(1);
    });
  });
}
