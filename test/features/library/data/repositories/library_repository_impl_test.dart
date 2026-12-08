import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/core/exceptions/app_exception.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/features/library/data/datasources/media_store_datasource.dart';
import 'package:open_music_player/features/library/data/repositories/library_repository_impl.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';

class MockMediaStoreDataSource extends Mock implements MediaStoreDataSource {}

class MockPermissionGateway extends Mock implements PermissionGateway {}

void main() {
  late MockMediaStoreDataSource dataSource;
  late MockPermissionGateway permissionGateway;
  late LibraryRepositoryImpl repository;

  setUp(() {
    dataSource = MockMediaStoreDataSource();
    permissionGateway = MockPermissionGateway();
    repository = LibraryRepositoryImpl(dataSource, permissionGateway);
  });

  Song song({
    required int id,
    String artist = 'Unknown Artist',
    String? album,
    int? albumId,
    String filePath = '/music/track.mp3',
  }) => Song(
    id: id,
    title: 'Song $id',
    artist: artist,
    album: album,
    albumId: albumId,
    duration: const Duration(minutes: 3),
    uri: 'content://media/external/audio/media/$id',
    filePath: filePath,
  );

  group('getSongs — permission gate', () {
    test('returns songs when permission is granted', () async {
      when(
        () => permissionGateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);
      when(() => dataSource.getSongs()).thenAnswer((_) async => [song(id: 1)]);

      final result = await repository.getSongs();

      expect(result, hasLength(1));
      verify(() => dataSource.getSongs()).called(1);
    });

    test(
      'throws PermissionRequiredException when denied, without querying the datasource',
      () async {
        when(
          () => permissionGateway.checkAudioPermissionStatus(),
        ).thenAnswer((_) async => AppPermissionStatus.denied);

        await expectLater(
          repository.getSongs(),
          throwsA(isA<PermissionRequiredException>()),
        );
        verifyNever(() => dataSource.getSongs());
      },
    );

    test(
      'throws PermissionRequiredException when permanently denied',
      () async {
        when(
          () => permissionGateway.checkAudioPermissionStatus(),
        ).thenAnswer((_) async => AppPermissionStatus.permanentlyDenied);

        await expectLater(
          repository.getSongs(),
          throwsA(isA<PermissionRequiredException>()),
        );
      },
    );

    test(
      'revoked mid-session: first call granted, second call denied',
      () async {
        var callCount = 0;
        when(() => permissionGateway.checkAudioPermissionStatus()).thenAnswer((
          _,
        ) async {
          callCount++;
          return callCount == 1
              ? AppPermissionStatus.granted
              : AppPermissionStatus.denied;
        });
        when(
          () => dataSource.getSongs(),
        ).thenAnswer((_) async => [song(id: 1)]);

        final first = await repository.getSongs();
        expect(first, hasLength(1));

        await expectLater(
          repository.getSongs(),
          throwsA(isA<PermissionRequiredException>()),
        );
        // Re-checked on EVERY call, not cached after first success.
        verify(() => permissionGateway.checkAudioPermissionStatus()).called(2);
      },
    );

    test('empty library returns an empty list, not an error', () async {
      when(
        () => permissionGateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);
      when(() => dataSource.getSongs()).thenAnswer((_) async => []);

      final result = await repository.getSongs();

      expect(result, isEmpty);
    });
  });

  group('getAlbums', () {
    test('groups songs by albumId', () async {
      when(
        () => permissionGateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);
      when(() => dataSource.getSongs()).thenAnswer(
        (_) async => [
          song(id: 1, album: 'A', albumId: 10),
          song(id: 2, album: 'A', albumId: 10),
          song(id: 3, album: 'B', albumId: 20),
        ],
      );

      final albums = await repository.getAlbums();

      expect(albums, hasLength(2));
      final albumA = albums.firstWhere((a) => a.id == 10);
      expect(albumA.trackCount, 2);
      expect(albumA.name, 'A');
    });

    test('songs with no album tag fall into the -1 bucket', () async {
      when(
        () => permissionGateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);
      when(() => dataSource.getSongs()).thenAnswer(
        // No album/albumId passed — relies on the `song()` helper's own
        // null defaults to exercise the "no album tag" case.
        (_) async => [song(id: 1)],
      );

      final albums = await repository.getAlbums();

      expect(albums.single.id, -1);
      expect(albums.single.name, 'Unknown Album');
    });
  });

  group('getArtists', () {
    test('groups by artist display name, including Unknown Artist', () async {
      when(
        () => permissionGateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);
      when(() => dataSource.getSongs()).thenAnswer(
        (_) async => [
          song(id: 1, artist: 'Artist A'),
          song(id: 2, artist: 'Artist A'),
          // Spelled out explicitly for readability, though it matches the
          // helper's own default.
          // ignore: avoid_redundant_argument_values
          song(id: 3, artist: 'Unknown Artist'),
        ],
      );

      final artists = await repository.getArtists();

      expect(artists, hasLength(2));
      final artistA = artists.firstWhere((a) => a.name == 'Artist A');
      expect(artistA.trackCount, 2);
    });
  });

  group('getFolders', () {
    test('groups by parent directory of filePath', () async {
      when(
        () => permissionGateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);
      when(() => dataSource.getSongs()).thenAnswer(
        (_) async => [
          song(id: 1, filePath: '/music/rock/one.mp3'),
          song(id: 2, filePath: '/music/rock/two.mp3'),
          song(id: 3, filePath: '/music/jazz/three.mp3'),
        ],
      );

      final folders = await repository.getFolders();

      expect(folders, hasLength(2));
      final rock = folders.firstWhere((f) => f.name == 'rock');
      expect(rock.songs, hasLength(2));
    });
  });
}
