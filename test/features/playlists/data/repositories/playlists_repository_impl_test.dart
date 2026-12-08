import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/playlists/data/datasources/playlists_datasource.dart';
import 'package:open_music_player/features/playlists/data/repositories/playlists_repository_impl.dart';

class MockPlaylistsDataSource extends Mock implements PlaylistsDataSource {}

void main() {
  late MockPlaylistsDataSource dataSource;
  late PlaylistsRepositoryImpl repository;

  setUp(() {
    dataSource = MockPlaylistsDataSource();
    repository = PlaylistsRepositoryImpl(dataSource);
  });

  group('simple delegation (4.1)', () {
    test('toggleFavorite delegates to the datasource', () async {
      when(() => dataSource.toggleFavorite(any())).thenAnswer((_) async {});
      await repository.toggleFavorite(7);
      verify(() => dataSource.toggleFavorite(7)).called(1);
    });

    test('createPlaylist delegates and returns the new id', () async {
      when(() => dataSource.createPlaylist(any())).thenAnswer((_) async => 42);
      final id = await repository.createPlaylist('Road Trip');
      expect(id, 42);
      verify(() => dataSource.createPlaylist('Road Trip')).called(1);
    });

    test('deletePlaylist delegates to the datasource', () async {
      when(() => dataSource.deletePlaylist(any())).thenAnswer((_) async {});
      await repository.deletePlaylist(1);
      verify(() => dataSource.deletePlaylist(1)).called(1);
    });

    test('addSongToPlaylist delegates to the datasource', () async {
      when(
        () => dataSource.addSongToPlaylist(any(), any()),
      ).thenAnswer((_) async {});
      await repository.addSongToPlaylist(1, 99);
      verify(() => dataSource.addSongToPlaylist(1, 99)).called(1);
    });

    test('removeSongFromPlaylist delegates to the datasource', () async {
      when(
        () => dataSource.removeSongFromPlaylist(any(), any()),
      ).thenAnswer((_) async {});
      await repository.removeSongFromPlaylist(1, 99);
      verify(() => dataSource.removeSongFromPlaylist(1, 99)).called(1);
    });

    test('reorderPlaylistSong delegates to the datasource', () async {
      when(
        () => dataSource.reorderPlaylistSong(any(), any(), any()),
      ).thenAnswer((_) async {});
      await repository.reorderPlaylistSong(1, 99, 3);
      verify(() => dataSource.reorderPlaylistSong(1, 99, 3)).called(1);
    });

    test('watchFavoriteSongIds delegates to the datasource stream', () async {
      when(
        () => dataSource.watchFavoriteSongIds(),
      ).thenAnswer((_) => Stream.value({1, 2}));
      await expectLater(repository.watchFavoriteSongIds(), emits({1, 2}));
    });

    test('watchPlaylistSongIds delegates to the datasource stream', () async {
      when(
        () => dataSource.watchPlaylistSongIds(any()),
      ).thenAnswer((_) => Stream.value([3, 1, 2]));
      await expectLater(repository.watchPlaylistSongIds(1), emits([3, 1, 2]));
    });

    test('watchHistorySongIds delegates to the datasource stream', () async {
      when(
        () => dataSource.watchHistorySongIds(),
      ).thenAnswer((_) => Stream.value([5, 4]));
      await expectLater(repository.watchHistorySongIds(), emits([5, 4]));
    });
  });

  group('recordPlayback — qualifying threshold (4.3, pure-math half)', () {
    test(
      'skip before threshold: played < min(50% duration, 30s) -> does not record',
      () async {
        await repository.recordPlayback(
          songId: 1,
          played: const Duration(seconds: 10),
          songDuration: const Duration(minutes: 1), // half = 30s, played=10s
        );

        verifyNever(() => dataSource.recordHistoryEntry(any()));
      },
    );

    test(
      'short song: threshold is 50% of duration (below the 30s cap) and is honored',
      () async {
        when(
          () => dataSource.recordHistoryEntry(any()),
        ).thenAnswer((_) async {});

        // 20s song -> half = 10s. 9s played does not qualify.
        await repository.recordPlayback(
          songId: 1,
          played: const Duration(seconds: 9),
          songDuration: const Duration(seconds: 20),
        );
        verifyNever(() => dataSource.recordHistoryEntry(any()));

        // 10s played clears the 10s threshold exactly.
        await repository.recordPlayback(
          songId: 1,
          played: const Duration(seconds: 10),
          songDuration: const Duration(seconds: 20),
        );
        verify(() => dataSource.recordHistoryEntry(1)).called(1);
      },
    );

    test(
      'long song: threshold is capped at 30s even though 50% is larger',
      () async {
        when(
          () => dataSource.recordHistoryEntry(any()),
        ).thenAnswer((_) async {});

        // 10 minute song -> half = 5 min, capped to 30s.
        // 29s played does not qualify.
        await repository.recordPlayback(
          songId: 2,
          played: const Duration(seconds: 29),
          songDuration: const Duration(minutes: 10),
        );
        verifyNever(() => dataSource.recordHistoryEntry(any()));

        // 30s played clears the capped threshold.
        await repository.recordPlayback(
          songId: 2,
          played: const Duration(seconds: 30),
          songDuration: const Duration(minutes: 10),
        );
        verify(() => dataSource.recordHistoryEntry(2)).called(1);
      },
    );

    test(
      'played at exactly the threshold qualifies (boundary inclusive)',
      () async {
        when(
          () => dataSource.recordHistoryEntry(any()),
        ).thenAnswer((_) async {});

        await repository.recordPlayback(
          songId: 3,
          played: const Duration(seconds: 30),
          songDuration: const Duration(seconds: 60),
        );

        verify(() => dataSource.recordHistoryEntry(3)).called(1);
      },
    );
  });
}
