import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/domain/usecases/load_queue_usecase.dart';
import 'package:open_music_player/features/player/domain/usecases/next_usecase.dart';
import 'package:open_music_player/features/player/domain/usecases/pause_usecase.dart';
import 'package:open_music_player/features/player/domain/usecases/play_usecase.dart';
import 'package:open_music_player/features/player/domain/usecases/previous_usecase.dart';
import 'package:open_music_player/features/player/domain/usecases/seek_usecase.dart';
import 'package:open_music_player/features/player/domain/usecases/set_repeat_mode_usecase.dart';
import 'package:open_music_player/features/player/domain/usecases/set_shuffle_usecase.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

void main() {
  late MockPlayerRepository repository;

  setUpAll(() {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(RepeatMode.off);
  });

  setUp(() {
    repository = MockPlayerRepository();
  });

  Song song({int id = 1}) => Song(
    id: id,
    title: 'Song $id',
    artist: 'Artist',
    album: null,
    albumId: null,
    duration: const Duration(minutes: 3),
    uri: 'content://media/external/audio/media/$id',
    filePath: '/music/$id.mp3',
  );

  group('LoadQueueUseCase', () {
    test(
      'forwards the queue and initialIndex to repository.loadQueue',
      () async {
        when(
          () => repository.loadQueue(
            any(),
            initialIndex: any(named: 'initialIndex'),
          ),
        ).thenAnswer((_) async {});
        final queue = [song(), song(id: 2)];
        final useCase = LoadQueueUseCase(repository);

        await useCase(queue, initialIndex: 1);

        verify(() => repository.loadQueue(queue, initialIndex: 1)).called(1);
      },
    );

    test('defaults initialIndex to 0 when not provided', () async {
      when(
        () => repository.loadQueue(
          any(),
          initialIndex: any(named: 'initialIndex'),
        ),
      ).thenAnswer((_) async {});
      final queue = [song()];
      final useCase = LoadQueueUseCase(repository);

      await useCase(queue);

      verify(() => repository.loadQueue(queue, initialIndex: 0)).called(1);
    });
  });

  group('PlayUseCase', () {
    test('delegates to repository.play', () async {
      when(() => repository.play()).thenAnswer((_) async {});
      final useCase = PlayUseCase(repository);

      await useCase();

      verify(() => repository.play()).called(1);
    });
  });

  group('PauseUseCase', () {
    test('delegates to repository.pause', () async {
      when(() => repository.pause()).thenAnswer((_) async {});
      final useCase = PauseUseCase(repository);

      await useCase();

      verify(() => repository.pause()).called(1);
    });
  });

  group('NextUseCase', () {
    test('delegates to repository.next', () async {
      when(() => repository.next()).thenAnswer((_) async {});
      final useCase = NextUseCase(repository);

      await useCase();

      verify(() => repository.next()).called(1);
    });
  });

  group('PreviousUseCase', () {
    test('delegates to repository.previous', () async {
      when(() => repository.previous()).thenAnswer((_) async {});
      final useCase = PreviousUseCase(repository);

      await useCase();

      verify(() => repository.previous()).called(1);
    });
  });

  group('SeekUseCase', () {
    test('forwards the exact position to repository.seek', () async {
      when(() => repository.seek(any())).thenAnswer((_) async {});
      final useCase = SeekUseCase(repository);
      const position = Duration(seconds: 42);

      await useCase(position);

      verify(() => repository.seek(position)).called(1);
    });
  });

  group('SetShuffleUseCase', () {
    test('forwards the enabled flag to repository.setShuffleEnabled', () async {
      when(() => repository.setShuffleEnabled(any())).thenAnswer((_) async {});
      final useCase = SetShuffleUseCase(repository);

      await useCase(true);

      verify(() => repository.setShuffleEnabled(true)).called(1);
    });
  });

  group('SetRepeatModeUseCase', () {
    test('forwards the mode to repository.setRepeatMode', () async {
      when(() => repository.setRepeatMode(any())).thenAnswer((_) async {});
      final useCase = SetRepeatModeUseCase(repository);

      await useCase(RepeatMode.all);

      verify(() => repository.setRepeatMode(RepeatMode.all)).called(1);
    });
  });
}
