import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/playlists/domain/entities/playlist.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/domain/usecases/add_song_to_playlist_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/create_playlist_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/delete_playlist_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/record_playback_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/remove_song_from_playlist_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/reorder_playlist_song_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/toggle_favorite_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/watch_favorite_song_ids_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/watch_history_song_ids_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/watch_playlist_song_ids_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/watch_playlists_usecase.dart';

class MockPlaylistsRepository extends Mock implements PlaylistsRepository {}

void main() {
  late MockPlaylistsRepository repository;

  setUpAll(() {
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    repository = MockPlaylistsRepository();
  });

  group('ToggleFavoriteUseCase', () {
    test('forwards the songId to repository.toggleFavorite', () async {
      when(() => repository.toggleFavorite(any())).thenAnswer((_) async {});
      final useCase = ToggleFavoriteUseCase(repository);

      await useCase(7);

      verify(() => repository.toggleFavorite(7)).called(1);
    });
  });

  group('CreatePlaylistUseCase', () {
    test(
      'forwards the name and returns the new playlist id from the repository',
      () async {
        when(
          () => repository.createPlaylist(any()),
        ).thenAnswer((_) async => 42);
        final useCase = CreatePlaylistUseCase(repository);

        final id = await useCase('My playlist');

        expect(id, 42);
        verify(() => repository.createPlaylist('My playlist')).called(1);
      },
    );
  });

  group('DeletePlaylistUseCase', () {
    test('forwards the playlistId to repository.deletePlaylist', () async {
      when(() => repository.deletePlaylist(any())).thenAnswer((_) async {});
      final useCase = DeletePlaylistUseCase(repository);

      await useCase(3);

      verify(() => repository.deletePlaylist(3)).called(1);
    });
  });

  group('AddSongToPlaylistUseCase', () {
    test(
      'forwards playlistId and songId to repository.addSongToPlaylist',
      () async {
        when(
          () => repository.addSongToPlaylist(any(), any()),
        ).thenAnswer((_) async {});
        final useCase = AddSongToPlaylistUseCase(repository);

        await useCase(1, 2);

        verify(() => repository.addSongToPlaylist(1, 2)).called(1);
      },
    );
  });

  group('RemoveSongFromPlaylistUseCase', () {
    test(
      'forwards playlistId and songId to repository.removeSongFromPlaylist',
      () async {
        when(
          () => repository.removeSongFromPlaylist(any(), any()),
        ).thenAnswer((_) async {});
        final useCase = RemoveSongFromPlaylistUseCase(repository);

        await useCase(1, 2);

        verify(() => repository.removeSongFromPlaylist(1, 2)).called(1);
      },
    );
  });

  group('ReorderPlaylistSongUseCase', () {
    test(
      'forwards playlistId, songId and newPosition to repository.reorderPlaylistSong',
      () async {
        when(
          () => repository.reorderPlaylistSong(any(), any(), any()),
        ).thenAnswer((_) async {});
        final useCase = ReorderPlaylistSongUseCase(repository);

        await useCase(1, 2, 3);

        verify(() => repository.reorderPlaylistSong(1, 2, 3)).called(1);
      },
    );
  });

  group('RecordPlaybackUseCase', () {
    test(
      'forwards named args to repository.recordPlayback unchanged',
      () async {
        when(
          () => repository.recordPlayback(
            songId: any(named: 'songId'),
            played: any(named: 'played'),
            songDuration: any(named: 'songDuration'),
          ),
        ).thenAnswer((_) async {});
        final useCase = RecordPlaybackUseCase(repository);

        await useCase(
          songId: 9,
          played: const Duration(seconds: 31),
          songDuration: const Duration(minutes: 2),
        );

        verify(
          () => repository.recordPlayback(
            songId: 9,
            played: const Duration(seconds: 31),
            songDuration: const Duration(minutes: 2),
          ),
        ).called(1);
      },
    );
  });

  group('WatchFavoriteSongIdsUseCase', () {
    test(
      'delegates to repository.watchFavoriteSongIds and forwards its stream',
      () {
        final controller = Stream<Set<int>>.value({1, 2, 3});
        when(
          () => repository.watchFavoriteSongIds(),
        ).thenAnswer((_) => controller);
        final useCase = WatchFavoriteSongIdsUseCase(repository);

        expect(useCase(), emits({1, 2, 3}));
        verify(() => repository.watchFavoriteSongIds()).called(1);
      },
    );
  });

  group('WatchHistorySongIdsUseCase', () {
    test(
      'delegates to repository.watchHistorySongIds and forwards its stream',
      () {
        final stream = Stream<List<int>>.value([3, 2, 1]);
        when(() => repository.watchHistorySongIds()).thenAnswer((_) => stream);
        final useCase = WatchHistorySongIdsUseCase(repository);

        expect(useCase(), emits([3, 2, 1]));
        verify(() => repository.watchHistorySongIds()).called(1);
      },
    );
  });

  group('WatchPlaylistSongIdsUseCase', () {
    test(
      'forwards playlistId to repository.watchPlaylistSongIds and the stream through',
      () {
        final stream = Stream<List<int>>.value([5, 6]);
        when(
          () => repository.watchPlaylistSongIds(any()),
        ).thenAnswer((_) => stream);
        final useCase = WatchPlaylistSongIdsUseCase(repository);

        expect(useCase(10), emits([5, 6]));
        verify(() => repository.watchPlaylistSongIds(10)).called(1);
      },
    );
  });

  group('WatchPlaylistsUseCase', () {
    test('delegates to repository.watchPlaylists and forwards its stream', () {
      final playlists = [
        Playlist(id: 1, name: 'Road trip', createdAt: DateTime(2026)),
      ];
      final stream = Stream<List<Playlist>>.value(playlists);
      when(() => repository.watchPlaylists()).thenAnswer((_) => stream);
      final useCase = WatchPlaylistsUseCase(repository);

      expect(useCase(), emits(playlists));
      verify(() => repository.watchPlaylists()).called(1);
    });
  });
}
