import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/album.dart';
import 'package:open_music_player/features/library/domain/entities/artist.dart';
import 'package:open_music_player/features/library/domain/entities/library_folder.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/domain/repositories/library_repository.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';

/// Tests the wiring in `library_providers.dart` itself (usecase providers ->
/// repository, top-level data providers -> usecase providers) — NOT
/// `LibraryRepositoryImpl` (covered by `library_repository_impl_test.dart`)
/// and NOT any real `on_audio_query`/platform-channel behaviour.
///
/// `libraryRepositoryProvider` is overridden directly with a mock, so the
/// real provider body (which builds `OnAudioQueryDataSource.live()` and
/// touches a platform channel) is never constructed — nothing in the
/// override graph depends on it once the leaf is replaced.
class MockLibraryRepository extends Mock implements LibraryRepository {}

void main() {
  late MockLibraryRepository repository;
  late ProviderContainer container;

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

  setUp(() {
    repository = MockLibraryRepository();
    container = ProviderContainer(
      overrides: [libraryRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  group('songsProvider', () {
    test(
      'resolves through getSongsUseCaseProvider down to the repository',
      () async {
        final songs = [song(), song(id: 2)];
        when(() => repository.getSongs()).thenAnswer((_) async => songs);

        final result = await container.read(songsProvider.future);

        expect(result, same(songs));
        verify(() => repository.getSongs()).called(1);
      },
    );

    test('propagates repository errors as an AsyncError', () async {
      when(
        () => repository.getSongs(),
      ).thenAnswer((_) async => throw Exception('boom'));
      // An active `listen` keeps the autoDispose provider alive while the
      // failed Future settles; `pumpEventQueue` flushes the microtasks
      // needed for the error to actually land in provider state.
      // Riverpod 3's FutureProvider auto-retries on error with backoff, so
      // the state right after the first failure is `AsyncLoading` with its
      // `error`/`isRetrying` fields set, not yet a final `AsyncError` —
      // checking `hasError` (true in both cases) is what actually matters
      // here: that the repository's exception reaches provider state at
      // all, not Riverpod's retry-timing internals.
      AsyncValue<List<dynamic>>? latest;
      container.listen(songsProvider, (_, next) => latest = next);

      await pumpEventQueue();

      expect(latest, isNotNull);
      expect(latest!.hasError, isTrue);
      expect(latest!.error, isA<Exception>());
    });
  });

  group('albumsProvider', () {
    test(
      'resolves through getAlbumsUseCaseProvider down to the repository',
      () async {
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

        final result = await container.read(albumsProvider.future);

        expect(result, same(albums));
        verify(() => repository.getAlbums()).called(1);
      },
    );
  });

  group('artistsProvider', () {
    test(
      'resolves through getArtistsUseCaseProvider down to the repository',
      () async {
        final artists = [
          const Artist(name: 'Artist', trackCount: 5, albumCount: 2),
        ];
        when(() => repository.getArtists()).thenAnswer((_) async => artists);

        final result = await container.read(artistsProvider.future);

        expect(result, same(artists));
        verify(() => repository.getArtists()).called(1);
      },
    );
  });

  group('foldersProvider', () {
    test(
      'resolves through getFoldersUseCaseProvider down to the repository',
      () async {
        final folders = [
          const LibraryFolder(path: '/music', name: 'music', songs: []),
        ];
        when(() => repository.getFolders()).thenAnswer((_) async => folders);

        final result = await container.read(foldersProvider.future);

        expect(result, same(folders));
        verify(() => repository.getFolders()).called(1);
      },
    );
  });

  group('getSongsUseCaseProvider', () {
    test(
      'the use case it exposes is wired to the overridden repository',
      () async {
        final songs = [song()];
        when(() => repository.getSongs()).thenAnswer((_) async => songs);

        final useCase = container.read(getSongsUseCaseProvider);
        final result = await useCase();

        expect(result, same(songs));
      },
    );
  });
}
