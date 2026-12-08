import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/album.dart';
import 'package:open_music_player/features/library/domain/entities/artist.dart';
import 'package:open_music_player/features/library/domain/entities/library_folder.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/domain/repositories/library_repository.dart';
import 'package:open_music_player/features/library/domain/usecases/get_albums_usecase.dart';
import 'package:open_music_player/features/library/domain/usecases/get_artists_usecase.dart';
import 'package:open_music_player/features/library/domain/usecases/get_folders_usecase.dart';
import 'package:open_music_player/features/library/domain/usecases/get_songs_usecase.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

void main() {
  late MockLibraryRepository repository;

  setUp(() {
    repository = MockLibraryRepository();
  });

  group('GetSongsUseCase', () {
    test('delegates to repository.getSongs and returns its result', () async {
      final songs = [
        const Song(
          id: 1,
          title: 'Song',
          artist: 'Artist',
          album: 'Album',
          albumId: 1,
          duration: Duration(minutes: 3),
          uri: 'content://media/external/audio/media/1',
          filePath: '/music/song.mp3',
        ),
      ];
      when(() => repository.getSongs()).thenAnswer((_) async => songs);
      final useCase = GetSongsUseCase(repository);

      final result = await useCase();

      expect(result, same(songs));
      verify(() => repository.getSongs()).called(1);
    });

    test('propagates errors thrown by the repository', () async {
      when(() => repository.getSongs()).thenThrow(Exception('boom'));
      final useCase = GetSongsUseCase(repository);

      expect(() => useCase(), throwsA(isA<Exception>()));
    });
  });

  group('GetAlbumsUseCase', () {
    test('delegates to repository.getAlbums and returns its result', () async {
      final albums = [
        const Album(
          id: 1,
          name: 'Album',
          artist: 'Artist',
          trackCount: 10,
          artworkUri: 'content://media/external/audio/albumart/1',
        ),
      ];
      when(() => repository.getAlbums()).thenAnswer((_) async => albums);
      final useCase = GetAlbumsUseCase(repository);

      final result = await useCase();

      expect(result, same(albums));
      verify(() => repository.getAlbums()).called(1);
    });
  });

  group('GetArtistsUseCase', () {
    test('delegates to repository.getArtists and returns its result', () async {
      final artists = [
        const Artist(name: 'Artist', trackCount: 5, albumCount: 2),
      ];
      when(() => repository.getArtists()).thenAnswer((_) async => artists);
      final useCase = GetArtistsUseCase(repository);

      final result = await useCase();

      expect(result, same(artists));
      verify(() => repository.getArtists()).called(1);
    });
  });

  group('GetFoldersUseCase', () {
    test('delegates to repository.getFolders and returns its result', () async {
      final folders = [
        const LibraryFolder(path: '/music', name: 'music', songs: []),
      ];
      when(() => repository.getFolders()).thenAnswer((_) async => folders);
      final useCase = GetFoldersUseCase(repository);

      final result = await useCase();

      expect(result, same(folders));
      verify(() => repository.getFolders()).called(1);
    });
  });
}
