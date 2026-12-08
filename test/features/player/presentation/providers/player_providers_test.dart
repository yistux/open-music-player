import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/player/domain/entities/player_state.dart';
import 'package:open_music_player/features/player/domain/entities/player_status.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';

/// Tests the wiring in `player_providers.dart` itself (the `playerState`
/// seed+forward generator, the 8 usecase providers ->
/// `playerRepositoryProvider`, and `NotificationPermissionNotifier`) — NOT
/// `PlayerRepositoryImpl` (covered by `player_repository_impl_test.dart`)
/// and NOT any real `just_audio`/platform-channel behaviour.
///
/// `playerRepositoryProvider` is overridden directly with a mock, so the
/// real provider body (which builds a `JustAudioDataSource.live()` and
/// touches a platform channel) is never constructed — same convention as
/// `library_providers_test.dart` and `player_controls_test.dart`.
class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockPermissionGateway extends Mock implements PermissionGateway {}

void main() {
  late MockPlayerRepository repository;
  late MockPermissionGateway gateway;
  late ProviderContainer container;

  final song = const Song(
    id: 1,
    title: 'Test Song',
    artist: 'Test Artist',
    album: 'Test Album',
    albumId: 1,
    duration: Duration(minutes: 3),
    uri: 'content://media/external/audio/media/1',
    filePath: '/music/test.mp3',
  );

  setUpAll(() {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(RepeatMode.off);
    registerFallbackValue(<Song>[]);
  });

  setUp(() {
    repository = MockPlayerRepository();
    gateway = MockPermissionGateway();
    container = ProviderContainer(
      overrides: [
        playerRepositoryProvider.overrideWithValue(repository),
        permissionGatewayProvider.overrideWithValue(gateway),
      ],
    );
    addTearDown(container.dispose);
  });

  group('playerStateProvider', () {
    // Riverpod 3's codegen `StreamProvider` only exposes `.future` (resolves
    // the first non-loading value) — no public `.stream` getter — so
    // ordering is asserted via `container.listen`'s callback sequence
    // instead of `expectLater(stream, emitsInOrder(...))`.
    test(
      'seeds PlayerState.initial() before forwarding the repository stream',
      () async {
        final controller = StreamController<PlayerState>();
        addTearDown(controller.close);
        when(() => repository.stateStream).thenAnswer((_) => controller.stream);

        final playing = PlayerState(
          queue: [song],
          currentIndex: 0,
          status: PlayerStatus.playing,
          position: Duration.zero,
          duration: song.duration,
          shuffleEnabled: false,
          repeatMode: RepeatMode.off,
        );

        final emitted = <PlayerState>[];
        container.listen<AsyncValue<PlayerState>>(playerStateProvider, (
          _,
          next,
        ) {
          next.whenData(emitted.add);
        });
        await pumpEventQueue();

        expect(emitted, hasLength(1));
        expect(emitted.single.status, PlayerStatus.stopped);
        expect(emitted.single.currentIndex, isNull);

        controller.add(playing);
        await pumpEventQueue();

        expect(emitted, hasLength(2));
        expect(emitted.last, same(playing));
        verify(() => repository.stateStream).called(1);
      },
    );

    test('forwards every subsequent repository emission, in order', () async {
      final controller = StreamController<PlayerState>();
      addTearDown(controller.close);
      when(() => repository.stateStream).thenAnswer((_) => controller.stream);

      final paused = PlayerState(
        queue: [song],
        currentIndex: 0,
        status: PlayerStatus.paused,
        position: const Duration(seconds: 5),
        duration: song.duration,
        shuffleEnabled: false,
        repeatMode: RepeatMode.off,
      );
      final playing = PlayerState(
        queue: [song],
        currentIndex: 0,
        status: PlayerStatus.playing,
        position: const Duration(seconds: 6),
        duration: song.duration,
        shuffleEnabled: false,
        repeatMode: RepeatMode.off,
      );

      final emitted = <PlayerState>[];
      container.listen<AsyncValue<PlayerState>>(playerStateProvider, (_, next) {
        next.whenData(emitted.add);
      });
      await pumpEventQueue();

      controller.add(paused);
      await pumpEventQueue();
      controller.add(playing);
      await pumpEventQueue();

      expect(emitted.map((s) => s.status), [
        PlayerStatus.stopped,
        PlayerStatus.paused,
        PlayerStatus.playing,
      ]);
      expect(emitted[1], same(paused));
      expect(emitted[2], same(playing));
    });
  });

  group('usecase providers', () {
    test('loadQueueUseCaseProvider delegates to the repository', () async {
      when(
        () => repository.loadQueue(
          any(),
          initialIndex: any(named: 'initialIndex'),
        ),
      ).thenAnswer((_) async {});

      await container.read(loadQueueUseCaseProvider)([song], initialIndex: 2);

      verify(() => repository.loadQueue([song], initialIndex: 2)).called(1);
    });

    test('playUseCaseProvider delegates to the repository', () async {
      when(() => repository.play()).thenAnswer((_) async {});

      await container.read(playUseCaseProvider)();

      verify(() => repository.play()).called(1);
    });

    test('pauseUseCaseProvider delegates to the repository', () async {
      when(() => repository.pause()).thenAnswer((_) async {});

      await container.read(pauseUseCaseProvider)();

      verify(() => repository.pause()).called(1);
    });

    test('nextUseCaseProvider delegates to the repository', () async {
      when(() => repository.next()).thenAnswer((_) async {});

      await container.read(nextUseCaseProvider)();

      verify(() => repository.next()).called(1);
    });

    test('previousUseCaseProvider delegates to the repository', () async {
      when(() => repository.previous()).thenAnswer((_) async {});

      await container.read(previousUseCaseProvider)();

      verify(() => repository.previous()).called(1);
    });

    test('seekUseCaseProvider delegates to the repository', () async {
      when(() => repository.seek(any())).thenAnswer((_) async {});

      await container.read(seekUseCaseProvider)(const Duration(seconds: 10));

      verify(() => repository.seek(const Duration(seconds: 10))).called(1);
    });

    test('setShuffleUseCaseProvider delegates to the repository', () async {
      when(() => repository.setShuffleEnabled(any())).thenAnswer((_) async {});

      await container.read(setShuffleUseCaseProvider)(true);

      verify(() => repository.setShuffleEnabled(true)).called(1);
    });

    test('setRepeatModeUseCaseProvider delegates to the repository', () async {
      when(() => repository.setRepeatMode(any())).thenAnswer((_) async {});

      await container.read(setRepeatModeUseCaseProvider)(RepeatMode.all);

      verify(() => repository.setRepeatMode(RepeatMode.all)).called(1);
    });
  });

  group('NotificationPermissionNotifier', () {
    test('build() returns null (not yet requested this session)', () {
      final state = container.read(notificationPermissionProvider);

      expect(state, isNull);
    });

    test(
      'ensureRequested() calls the gateway exactly once and stores the result',
      () async {
        when(
          () => gateway.requestNotificationPermission(),
        ).thenAnswer((_) async => AppPermissionStatus.granted);

        final notifier = container.read(
          notificationPermissionProvider.notifier,
        );
        await notifier.ensureRequested();

        expect(
          container.read(notificationPermissionProvider),
          AppPermissionStatus.granted,
        );
        verify(() => gateway.requestNotificationPermission()).called(1);
      },
    );

    test('a second ensureRequested() call in the same session is a no-op '
        '(does not call the gateway again)', () async {
      when(
        () => gateway.requestNotificationPermission(),
      ).thenAnswer((_) async => AppPermissionStatus.denied);

      final notifier = container.read(notificationPermissionProvider.notifier);
      await notifier.ensureRequested();
      await notifier.ensureRequested();

      expect(
        container.read(notificationPermissionProvider),
        AppPermissionStatus.denied,
      );
      verify(() => gateway.requestNotificationPermission()).called(1);
    });
  });
}
