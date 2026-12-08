import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';
import 'package:open_music_player/features/library/domain/entities/library_folder.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/presentation/pages/folder_detail_page.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';

/// Widget tests for `FolderDetailPage`. Only the AppBar title / folder
/// lookup / empty-state are exercised here — the per-song tile, favorite,
/// add-to-playlist and tap-to-play behaviors are `SongTileList`'s own
/// concern and already covered via `song_list_view_test.dart`.
class MockPlaylistsRepository extends Mock implements PlaylistsRepository {}

class MockPlayerRepository extends Mock implements PlayerRepository {}

class _FakePermissionGateway implements PermissionGateway {
  @override
  Future<AppPermissionStatus> checkAudioPermissionStatus() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus> requestAudioPermission() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async =>
      AppPermissionStatus.granted;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<AppPermissionStatus> requestManageExternalStoragePermission() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus>
  checkManageExternalStoragePermissionStatus() async =>
      AppPermissionStatus.granted;
}

void main() {
  late MockPlaylistsRepository playlistsRepository;
  late MockPlayerRepository playerRepository;

  setUp(() {
    playlistsRepository = MockPlaylistsRepository();
    playerRepository = MockPlayerRepository();
  });

  Widget buildPage({
    required String folderPath,
    required List<LibraryFolder> folders,
  }) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => FolderDetailPage(folderPath: folderPath),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        foldersProvider.overrideWith((ref) async => folders),
        favoritesProvider.overrideWith((ref) => Stream.value(const <int>{})),
        playlistsProvider.overrideWith((ref) => Stream.value(const [])),
        playlistsRepositoryProvider.overrideWithValue(playlistsRepository),
        playerRepositoryProvider.overrideWithValue(playerRepository),
        permissionGatewayProvider.overrideWithValue(_FakePermissionGateway()),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets("shows the matching folder's name in the AppBar and its songs", (
    tester,
  ) async {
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
      buildPage(folderPath: folder.path, folders: [folder]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Road Trip'), findsOneWidget);
    expect(find.text('Folder Song'), findsOneWidget);
  });

  testWidgets('shows the empty-state message when the folder has no songs', (
    tester,
  ) async {
    final folder = const LibraryFolder(
      path: '/music/Empty',
      name: 'Empty',
      songs: [],
    );

    await tester.pumpWidget(
      buildPage(folderPath: folder.path, folders: [folder]),
    );
    await tester.pumpAndSettle();

    expect(find.text('No songs in this folder.'), findsOneWidget);
  });

  testWidgets(
    'falls back to a generic AppBar title when the folder path is not '
    'found (e.g. after a rescan removed it)',
    (tester) async {
      await tester.pumpWidget(
        buildPage(folderPath: '/music/Gone', folders: const []),
      );
      await tester.pumpAndSettle();

      expect(find.text('Folder'), findsOneWidget);
      expect(find.text('No songs in this folder.'), findsOneWidget);
    },
  );
}
