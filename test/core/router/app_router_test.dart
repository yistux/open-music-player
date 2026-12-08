import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';
import 'package:open_music_player/core/router/app_router.dart';
import 'package:open_music_player/features/file_explorer/domain/repositories/file_explorer_repository.dart';
import 'package:open_music_player/features/file_explorer/presentation/providers/file_explorer_providers.dart';
import 'package:open_music_player/features/library/domain/entities/library_folder.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';
import 'package:open_music_player/features/player/data/datasources/audio_focus_handler.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';
import 'package:open_music_player/features/playlists/domain/entities/playlist.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';
import 'package:open_music_player/main.dart';

/// Covers the two `appRouterProvider` `GoRoute` builder lambdas that
/// `widget_test.dart`'s smoke test never reaches (`/` is its
/// `initialLocation`, so only that builder and `/player`'s — on the same
/// line as its `GoRoute(...)` call — run incidentally): `/playlists` and
/// `/playlists/:id`. Navigates the *real* `appRouterProvider`/`App` via
/// `router.go(...)`, same convention as `widget_test.dart` for the
/// permission/audio-focus platform-channel leafs, plus repository-layer
/// mocks (`playlistsRepositoryProvider`, `playerRepositoryProvider`) and
/// `songsProvider` so nothing touches the real `AppDatabase`/MediaStore.
class MockPlaylistsRepository extends Mock implements PlaylistsRepository {}

class MockPlayerRepository extends Mock implements PlayerRepository {}

class _FakePermissionGateway implements PermissionGateway {
  _FakePermissionGateway({this.storageStatus = AppPermissionStatus.denied});

  final AppPermissionStatus storageStatus;

  @override
  Future<AppPermissionStatus> checkAudioPermissionStatus() async =>
      AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestAudioPermission() async =>
      AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async =>
      AppPermissionStatus.denied;

  @override
  Future<bool> openAppSettings() async => false;

  @override
  Future<AppPermissionStatus> requestManageExternalStoragePermission() async =>
      storageStatus;

  @override
  Future<AppPermissionStatus>
  checkManageExternalStoragePermissionStatus() async => storageStatus;
}

class MockFileExplorerRepository extends Mock
    implements FileExplorerRepository {}

class _FakeAudioFocusHandler extends AudioFocusHandler {
  _FakeAudioFocusHandler() : super(() async {});

  @override
  Future<void> init() async {}
}

void main() {
  late MockPlaylistsRepository playlistsRepository;
  late MockPlayerRepository playerRepository;

  setUp(() {
    playlistsRepository = MockPlaylistsRepository();
    playerRepository = MockPlayerRepository();
    when(
      () => playerRepository.stateStream,
    ).thenAnswer((_) => const Stream.empty());
  });

  Widget buildApp() => ProviderScope(
    overrides: [
      permissionGatewayProvider.overrideWithValue(_FakePermissionGateway()),
      audioFocusHandlerProvider.overrideWith((ref) => _FakeAudioFocusHandler()),
      playlistsRepositoryProvider.overrideWithValue(playlistsRepository),
      playerRepositoryProvider.overrideWithValue(playerRepository),
      songsProvider.overrideWith((ref) async => const []),
      favoritesProvider.overrideWith((ref) => Stream.value(const {})),
      playlistsProvider.overrideWith(
        (ref) => Stream.value([
          Playlist(id: 7, name: 'Road Trip', createdAt: DateTime(2024)),
        ]),
      ),
      watchPlaylistSongIdsProvider(
        7,
      ).overrideWith((ref) => Stream.value(const <int>[])),
    ],
    child: const App(),
  );

  testWidgets('navigating to /playlists renders PlaylistsPage', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    container.read(appRouterProvider).go('/playlists');
    await tester.pumpAndSettle();

    expect(find.text('Playlists'), findsOneWidget);
  });

  testWidgets(
    'navigating to /playlists/:id renders PlaylistDetailPage with the '
    'parsed int id',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(App)),
      );
      container.read(appRouterProvider).go('/playlists/7');
      await tester.pumpAndSettle();

      expect(find.text('Road Trip'), findsOneWidget);
      expect(find.text('This playlist has no songs yet.'), findsOneWidget);
    },
  );

  testWidgets(
    'navigating to /library/folders/:path renders FolderDetailPage with '
    'the decoded folder path',
    (tester) async {
      final song = const Song(
        id: 1,
        title: 'Folder Song',
        artist: 'Artist A',
        album: null,
        albumId: null,
        duration: Duration(minutes: 3),
        uri: 'content://media/external/audio/media/1',
        filePath: '/music/Road Trip/1.mp3',
      );
      final folder = LibraryFolder(
        path: '/music/Road Trip',
        name: 'Road Trip',
        songs: [song],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            permissionGatewayProvider.overrideWithValue(
              _FakePermissionGateway(),
            ),
            audioFocusHandlerProvider.overrideWith(
              (ref) => _FakeAudioFocusHandler(),
            ),
            playlistsRepositoryProvider.overrideWithValue(playlistsRepository),
            playerRepositoryProvider.overrideWithValue(playerRepository),
            songsProvider.overrideWith((ref) async => [song]),
            foldersProvider.overrideWith((ref) async => [folder]),
            favoritesProvider.overrideWith((ref) => Stream.value(const {})),
            playlistsProvider.overrideWith((ref) => Stream.value(const [])),
          ],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(App)),
      );
      container
          .read(appRouterProvider)
          .go('/library/folders/${Uri.encodeComponent(folder.path)}');
      await tester.pumpAndSettle();

      expect(find.text('Road Trip'), findsOneWidget);
      expect(find.text('Folder Song'), findsOneWidget);
    },
  );

  testWidgets(
    'navigating to /explorer without a path shows the storage access gate '
    'when permission is not granted',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(App)),
      );
      container.read(appRouterProvider).go('/explorer');
      await tester.pumpAndSettle();

      expect(find.text('Browse files'), findsOneWidget);
    },
  );

  testWidgets(
    'navigating to /explorer?path=... decodes the query param and lists '
    'that directory once storage access is granted',
    (tester) async {
      final repository = MockFileExplorerRepository();
      when(() => repository.rootPath).thenReturn('/storage/emulated/0');
      when(
        () => repository.listDirectory('/music/Road Trip'),
      ).thenAnswer((_) async => const []);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            permissionGatewayProvider.overrideWithValue(
              _FakePermissionGateway(
                storageStatus: AppPermissionStatus.granted,
              ),
            ),
            audioFocusHandlerProvider.overrideWith(
              (ref) => _FakeAudioFocusHandler(),
            ),
            playlistsRepositoryProvider.overrideWithValue(playlistsRepository),
            playerRepositoryProvider.overrideWithValue(playerRepository),
            songsProvider.overrideWith((ref) async => const []),
            favoritesProvider.overrideWith((ref) => Stream.value(const {})),
            playlistsProvider.overrideWith((ref) => Stream.value(const [])),
            fileExplorerRepositoryProvider.overrideWithValue(repository),
          ],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(App)),
      );
      container
          .read(appRouterProvider)
          .go('/explorer?path=${Uri.encodeComponent('/music/Road Trip')}');
      await tester.pumpAndSettle();

      expect(find.text('Road Trip'), findsOneWidget);
      expect(find.text('This folder is empty.'), findsOneWidget);
    },
  );
}
