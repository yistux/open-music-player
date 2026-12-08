import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';
import 'package:open_music_player/features/playlists/domain/entities/playlist.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';

/// Tests the wiring in `playlists_providers.dart` itself (the 4 stream
/// providers -> their usecase providers, the `watchPlaylistSongIds` family,
/// the `favoriteSongs`/`playlistSongs` join providers, and the 11 usecase
/// providers) — NOT `PlaylistsRepositoryImpl` (covered by
/// `playlists_repository_impl_test.dart`) and NOT any real `drift`/SQLite
/// behaviour.
///
/// `playlistsRepositoryProvider` is overridden directly with a mock, so the
/// real provider body (which builds an `AppDatabase()` and opens a drift
/// connection) is never constructed. `songsProvider` (from
/// `library_providers.dart`) is likewise overridden directly, since the
/// join providers need a controllable song listing without touching
/// `libraryRepositoryProvider`/`on_audio_query` at all — same
/// override-the-leaf-you-need convention as `library_providers_test.dart`
/// and `player_providers_test.dart`.
class MockPlaylistsRepository extends Mock implements PlaylistsRepository {}

void main() {
  late MockPlaylistsRepository repository;
  late ProviderContainer container;

  Song song({required int id}) => Song(
    id: id,
    title: 'Song $id',
    artist: 'Artist',
    album: null,
    albumId: null,
    duration: const Duration(minutes: 3),
    uri: 'content://media/external/audio/media/$id',
    filePath: '/music/$id.mp3',
  );

  Playlist playlist({int id = 1, String name = 'My Playlist'}) =>
      Playlist(id: id, name: name, createdAt: DateTime(2026));

  setUp(() {
    repository = MockPlaylistsRepository();
    container = ProviderContainer(
      overrides: [playlistsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  group('favoritesProvider', () {
    test(
      'forwards watchFavoriteSongIds() emissions from the repository',
      () async {
        final controller = StreamController<Set<int>>();
        addTearDown(controller.close);
        when(
          () => repository.watchFavoriteSongIds(),
        ).thenAnswer((_) => controller.stream);

        // Riverpod 3's codegen `StreamProvider` only exposes `.future`
        // (resolves the first non-loading value), not a public `.stream`
        // getter — emissions are captured via `container.listen` instead.
        final emitted = <Set<int>>[];
        container.listen<AsyncValue<Set<int>>>(favoritesProvider, (_, next) {
          next.whenData(emitted.add);
        });

        controller.add({1, 2});
        await pumpEventQueue();

        expect(emitted, [
          {1, 2},
        ]);
        verify(() => repository.watchFavoriteSongIds()).called(1);
      },
    );
  });

  group('playlistsProvider', () {
    test('forwards watchPlaylists() emissions from the repository', () async {
      final controller = StreamController<List<Playlist>>();
      addTearDown(controller.close);
      when(
        () => repository.watchPlaylists(),
      ).thenAnswer((_) => controller.stream);
      final p = playlist();

      final emitted = <List<Playlist>>[];
      container.listen<AsyncValue<List<Playlist>>>(playlistsProvider, (
        _,
        next,
      ) {
        next.whenData(emitted.add);
      });

      controller.add([p]);
      await pumpEventQueue();

      expect(emitted, [
        [p],
      ]);
    });
  });

  group('historyProvider', () {
    test(
      'forwards watchHistorySongIds() emissions from the repository',
      () async {
        final controller = StreamController<List<int>>();
        addTearDown(controller.close);
        when(
          () => repository.watchHistorySongIds(),
        ).thenAnswer((_) => controller.stream);

        final emitted = <List<int>>[];
        container.listen<AsyncValue<List<int>>>(historyProvider, (_, next) {
          next.whenData(emitted.add);
        });

        controller.add([3, 2, 1]);
        await pumpEventQueue();

        expect(emitted, [
          [3, 2, 1],
        ]);
      },
    );
  });

  group('watchPlaylistSongIdsProvider (family)', () {
    test(
      'forwards watchPlaylistSongIds(playlistId) for the requested id only',
      () async {
        final controllerA = StreamController<List<int>>();
        final controllerB = StreamController<List<int>>();
        addTearDown(controllerA.close);
        addTearDown(controllerB.close);
        when(
          () => repository.watchPlaylistSongIds(1),
        ).thenAnswer((_) => controllerA.stream);
        when(
          () => repository.watchPlaylistSongIds(2),
        ).thenAnswer((_) => controllerB.stream);

        final emittedA = <List<int>>[];
        final emittedB = <List<int>>[];
        container.listen<AsyncValue<List<int>>>(
          watchPlaylistSongIdsProvider(1),
          (_, next) => next.whenData(emittedA.add),
        );
        container.listen<AsyncValue<List<int>>>(
          watchPlaylistSongIdsProvider(2),
          (_, next) => next.whenData(emittedB.add),
        );

        controllerA.add([10, 20]);
        controllerB.add([99]);
        await pumpEventQueue();

        expect(emittedA, [
          [10, 20],
        ]);
        expect(emittedB, [
          [99],
        ]);
        verify(() => repository.watchPlaylistSongIds(1)).called(1);
        verify(() => repository.watchPlaylistSongIds(2)).called(1);
      },
    );
  });

  group('favoriteSongsProvider', () {
    test(
      'joins favorite ids against the library listing, in library order',
      () async {
        final songsController = StreamController<Set<int>>();
        addTearDown(songsController.close);
        when(
          () => repository.watchFavoriteSongIds(),
        ).thenAnswer((_) => songsController.stream);

        final allSongs = [song(id: 1), song(id: 2), song(id: 3)];
        container = ProviderContainer(
          overrides: [
            playlistsRepositoryProvider.overrideWithValue(repository),
            songsProvider.overrideWith((ref) async => allSongs),
          ],
        );
        addTearDown(container.dispose);

        songsController.add({2, 3});

        // `favoriteSongsProvider` watches `favoritesProvider`'s AsyncValue
        // directly (not `.future`), per the provider's own doc comment —
        // force a read so the dependency graph attaches, then let the
        // favorites stream's first emission settle before reading again.
        container.listen<AsyncValue<Set<int>>>(favoritesProvider, (_, _) {});
        await pumpEventQueue();

        final result = await container.read(favoriteSongsProvider.future);

        expect(result.map((s) => s.id), [2, 3]);
      },
    );

    test('omits a favorite id with no matching song in the library '
        '(deleted-from-device case)', () async {
      final songsController = StreamController<Set<int>>();
      addTearDown(songsController.close);
      when(
        () => repository.watchFavoriteSongIds(),
      ).thenAnswer((_) => songsController.stream);

      final allSongs = [song(id: 1)];
      container = ProviderContainer(
        overrides: [
          playlistsRepositoryProvider.overrideWithValue(repository),
          songsProvider.overrideWith((ref) async => allSongs),
        ],
      );
      addTearDown(container.dispose);

      // id 999 is favorited but no longer present in the library listing.
      songsController.add({1, 999});
      container.listen<AsyncValue<Set<int>>>(favoritesProvider, (_, _) {});
      await pumpEventQueue();

      final result = await container.read(favoriteSongsProvider.future);

      expect(result.map((s) => s.id), [1]);
    });

    test(
      're-runs on a later favorites emission, not just the first one',
      () async {
        final songsController = StreamController<Set<int>>();
        addTearDown(songsController.close);
        when(
          () => repository.watchFavoriteSongIds(),
        ).thenAnswer((_) => songsController.stream);

        final allSongs = [song(id: 1), song(id: 2)];
        container = ProviderContainer(
          overrides: [
            playlistsRepositoryProvider.overrideWithValue(repository),
            songsProvider.overrideWith((ref) async => allSongs),
          ],
        );
        addTearDown(container.dispose);

        container.listen(favoriteSongsProvider, (_, _) {});

        songsController.add({1});
        await pumpEventQueue();
        expect(
          (await container.read(favoriteSongsProvider.future)).map((s) => s.id),
          [1],
        );

        songsController.add({1, 2});
        await pumpEventQueue();
        expect(
          (await container.read(favoriteSongsProvider.future)).map((s) => s.id),
          [1, 2],
        );
      },
    );
  });

  group('playlistSongsProvider (family)', () {
    test('joins a playlist\'s ordered song ids against the library listing, '
        'preserving playlist order (not library order)', () async {
      final idsController = StreamController<List<int>>();
      addTearDown(idsController.close);
      when(
        () => repository.watchPlaylistSongIds(1),
      ).thenAnswer((_) => idsController.stream);

      // Library order is 1, 2, 3 — playlist order below is 3, 1.
      final allSongs = [song(id: 1), song(id: 2), song(id: 3)];
      container = ProviderContainer(
        overrides: [
          playlistsRepositoryProvider.overrideWithValue(repository),
          songsProvider.overrideWith((ref) async => allSongs),
        ],
      );
      addTearDown(container.dispose);

      idsController.add([3, 1]);
      container.listen<AsyncValue<List<int>>>(
        watchPlaylistSongIdsProvider(1),
        (_, _) {},
      );
      await pumpEventQueue();

      final result = await container.read(playlistSongsProvider(1).future);

      expect(result.map((s) => s.id), [3, 1]);
    });

    test('omits a playlist song id with no matching library song', () async {
      final idsController = StreamController<List<int>>();
      addTearDown(idsController.close);
      when(
        () => repository.watchPlaylistSongIds(1),
      ).thenAnswer((_) => idsController.stream);

      final allSongs = [song(id: 1)];
      container = ProviderContainer(
        overrides: [
          playlistsRepositoryProvider.overrideWithValue(repository),
          songsProvider.overrideWith((ref) async => allSongs),
        ],
      );
      addTearDown(container.dispose);

      idsController.add([1, 777]);
      container.listen<AsyncValue<List<int>>>(
        watchPlaylistSongIdsProvider(1),
        (_, _) {},
      );
      await pumpEventQueue();

      final result = await container.read(playlistSongsProvider(1).future);

      expect(result.map((s) => s.id), [1]);
    });
  });

  group('usecase providers', () {
    setUpAll(() {
      registerFallbackValue(const Duration(seconds: 1));
    });

    test('toggleFavoriteUseCaseProvider delegates to the repository', () async {
      when(() => repository.toggleFavorite(any())).thenAnswer((_) async {});

      await container.read(toggleFavoriteUseCaseProvider)(5);

      verify(() => repository.toggleFavorite(5)).called(1);
    });

    test('createPlaylistUseCaseProvider delegates to the repository', () async {
      when(() => repository.createPlaylist(any())).thenAnswer((_) async => 42);

      final id = await container.read(createPlaylistUseCaseProvider)(
        'Road Trip',
      );

      expect(id, 42);
      verify(() => repository.createPlaylist('Road Trip')).called(1);
    });

    test('deletePlaylistUseCaseProvider delegates to the repository', () async {
      when(() => repository.deletePlaylist(any())).thenAnswer((_) async {});

      await container.read(deletePlaylistUseCaseProvider)(7);

      verify(() => repository.deletePlaylist(7)).called(1);
    });

    test(
      'addSongToPlaylistUseCaseProvider delegates to the repository',
      () async {
        when(
          () => repository.addSongToPlaylist(any(), any()),
        ).thenAnswer((_) async {});

        await container.read(addSongToPlaylistUseCaseProvider)(1, 2);

        verify(() => repository.addSongToPlaylist(1, 2)).called(1);
      },
    );

    test(
      'removeSongFromPlaylistUseCaseProvider delegates to the repository',
      () async {
        when(
          () => repository.removeSongFromPlaylist(any(), any()),
        ).thenAnswer((_) async {});

        await container.read(removeSongFromPlaylistUseCaseProvider)(1, 2);

        verify(() => repository.removeSongFromPlaylist(1, 2)).called(1);
      },
    );

    test(
      'reorderPlaylistSongUseCaseProvider delegates to the repository',
      () async {
        when(
          () => repository.reorderPlaylistSong(any(), any(), any()),
        ).thenAnswer((_) async {});

        await container.read(reorderPlaylistSongUseCaseProvider)(1, 2, 3);

        verify(() => repository.reorderPlaylistSong(1, 2, 3)).called(1);
      },
    );

    test('recordPlaybackUseCaseProvider delegates to the repository', () async {
      when(
        () => repository.recordPlayback(
          songId: any(named: 'songId'),
          played: any(named: 'played'),
          songDuration: any(named: 'songDuration'),
        ),
      ).thenAnswer((_) async {});

      await container.read(recordPlaybackUseCaseProvider)(
        songId: 1,
        played: const Duration(seconds: 30),
        songDuration: const Duration(seconds: 60),
      );

      verify(
        () => repository.recordPlayback(
          songId: 1,
          played: const Duration(seconds: 30),
          songDuration: const Duration(seconds: 60),
        ),
      ).called(1);
    });

    test(
      'watchFavoriteSongIdsUseCaseProvider delegates to the repository',
      () async {
        final controller = StreamController<Set<int>>();
        addTearDown(controller.close);
        when(
          () => repository.watchFavoriteSongIds(),
        ).thenAnswer((_) => controller.stream);

        final stream = container.read(watchFavoriteSongIdsUseCaseProvider)();
        final expectation = expectLater(stream, emits({1}));
        controller.add({1});
        await expectation;
      },
    );

    test('watchPlaylistsUseCaseProvider delegates to the repository', () async {
      final controller = StreamController<List<Playlist>>();
      addTearDown(controller.close);
      when(
        () => repository.watchPlaylists(),
      ).thenAnswer((_) => controller.stream);
      final p = playlist();

      final stream = container.read(watchPlaylistsUseCaseProvider)();
      final expectation = expectLater(stream, emits([p]));
      controller.add([p]);
      await expectation;
    });

    test('watchPlaylistSongIdsUseCaseProvider delegates to the repository, '
        'forwarding the playlistId argument', () async {
      final controller = StreamController<List<int>>();
      addTearDown(controller.close);
      when(
        () => repository.watchPlaylistSongIds(9),
      ).thenAnswer((_) => controller.stream);

      final stream = container.read(watchPlaylistSongIdsUseCaseProvider)(9);
      final expectation = expectLater(stream, emits([1, 2]));
      controller.add([1, 2]);
      await expectation;
    });

    test(
      'watchHistorySongIdsUseCaseProvider delegates to the repository',
      () async {
        final controller = StreamController<List<int>>();
        addTearDown(controller.close);
        when(
          () => repository.watchHistorySongIds(),
        ).thenAnswer((_) => controller.stream);

        final stream = container.read(watchHistorySongIdsUseCaseProvider)();
        final expectation = expectLater(stream, emits([5]));
        controller.add([5]);
        await expectation;
      },
    );
  });
}
