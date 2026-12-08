import 'dart:async';

// `material.dart` re-exports its own `RepeatMode` (from
// `repeating_animation_builder.dart`), which collides by name with the
// domain entity of the same name used in this test — hidden here, same
// convention as `player_controls.dart`.
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';
import 'package:open_music_player/features/player/domain/entities/player_state.dart';
import 'package:open_music_player/features/player/domain/entities/player_status.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';
import 'package:open_music_player/features/playlists/domain/entities/playlist.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/presentation/pages/playlists_page.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';

/// Widget tests for `PlaylistsPage`. `playlistsRepositoryProvider` is
/// overridden directly with a mock (the repository-layer leaf), so nothing
/// in the override graph ever constructs the real `appDatabaseProvider`
/// (a live `drift`/`AppDatabase()` connection) — same strategy as
/// `playlists_providers_test.dart`/`library_page_test.dart`. `songsProvider`
/// is overridden too, since `favoriteSongsProvider` joins favorite ids
/// against the library listing and must not touch `on_audio_query`.
/// `playerRepositoryProvider` and `permissionGatewayProvider` are overridden
/// the same way `song_list_view_test.dart` does, since tapping a favorite
/// now plays it instead of toggling it off.
class MockPlaylistsRepository extends Mock implements PlaylistsRepository {}

class MockPlayerRepository extends Mock implements PlayerRepository {}

class _FakePermissionGateway implements PermissionGateway {
  int notificationRequestCount = 0;

  @override
  Future<AppPermissionStatus> checkAudioPermissionStatus() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus> requestAudioPermission() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    notificationRequestCount++;
    return AppPermissionStatus.granted;
  }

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
  late MockPlaylistsRepository repository;
  late MockPlayerRepository playerRepository;
  late _FakePermissionGateway permissionGateway;
  late StreamController<Set<int>> favoritesController;
  late StreamController<List<Playlist>> playlistsController;

  final librarySongs = [
    const Song(
      id: 1,
      title: 'Favorite Song',
      artist: 'Artist A',
      album: null,
      albumId: null,
      duration: Duration(minutes: 3),
      uri: 'content://media/external/audio/media/1',
      filePath: '/music/1.mp3',
    ),
  ];

  setUpAll(() {
    registerFallbackValue(const Duration(seconds: 1));
    registerFallbackValue(<Song>[]);
  });

  setUp(() {
    repository = MockPlaylistsRepository();
    playerRepository = MockPlayerRepository();
    permissionGateway = _FakePermissionGateway();
    favoritesController = StreamController<Set<int>>.broadcast();
    playlistsController = StreamController<List<Playlist>>.broadcast();
    when(
      () => repository.watchFavoriteSongIds(),
    ).thenAnswer((_) => favoritesController.stream);
    when(
      () => repository.watchPlaylists(),
    ).thenAnswer((_) => playlistsController.stream);
  });

  tearDown(() async {
    await favoritesController.close();
    await playlistsController.close();
  });

  Widget buildPage({PlayerState? currentPlayerState}) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const PlaylistsPage()),
        GoRoute(
          path: '/player',
          builder: (context, state) =>
              const Scaffold(body: Text('PLAYER PAGE')),
        ),
        GoRoute(
          path: '/explorer',
          builder: (context, state) =>
              const Scaffold(body: Text('EXPLORER PAGE')),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        playlistsRepositoryProvider.overrideWithValue(repository),
        songsProvider.overrideWith((ref) async => librarySongs),
        playerRepositoryProvider.overrideWithValue(playerRepository),
        permissionGatewayProvider.overrideWithValue(permissionGateway),
        if (currentPlayerState != null)
          playerStateProvider.overrideWith(
            (ref) => Stream.value(currentPlayerState),
          ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  group('favorites section', () {
    testWidgets('shows the empty-state message when there are no favorites', (
      tester,
    ) async {
      await tester.pumpWidget(buildPage());
      favoritesController.add(const {});
      playlistsController.add(const []);
      await tester.pumpAndSettle();

      expect(find.text('No favorites yet.'), findsOneWidget);
    });

    testWidgets('renders a favorited song with title and artist', (
      tester,
    ) async {
      await tester.pumpWidget(buildPage());
      favoritesController.add({1});
      playlistsController.add(const []);
      await tester.pumpAndSettle();

      expect(find.text('Favorite Song'), findsOneWidget);
      expect(find.text('Artist A'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets(
      'tapping a favorited song plays it instead of toggling it off',
      (tester) async {
        when(
          () => playerRepository.loadQueue(
            any(),
            initialIndex: any(named: 'initialIndex'),
          ),
        ).thenAnswer((_) async {});
        when(() => playerRepository.play()).thenAnswer((_) async {});

        await tester.pumpWidget(buildPage());
        favoritesController.add({1});
        playlistsController.add(const []);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Favorite Song'));
        await tester.pumpAndSettle();

        verifyNever(() => repository.toggleFavorite(any()));
        verify(
          () => playerRepository.loadQueue(librarySongs, initialIndex: 0),
        ).called(1);
        verify(() => playerRepository.play()).called(1);
        expect(find.text('PLAYER PAGE'), findsOneWidget);
      },
    );

    testWidgets(
      'tapping the heart icon calls toggleFavoriteUseCase with its id',
      (tester) async {
        when(() => repository.toggleFavorite(any())).thenAnswer((_) async {});

        await tester.pumpWidget(buildPage());
        favoritesController.add({1});
        playlistsController.add(const []);
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.favorite));
        await tester.pumpAndSettle();

        verify(() => repository.toggleFavorite(1)).called(1);
      },
    );

    testWidgets(
      'highlights the currently-playing favorite with a graphic_eq icon',
      (tester) async {
        await tester.pumpWidget(
          buildPage(
            currentPlayerState: PlayerState(
              queue: librarySongs,
              currentIndex: 0,
              status: PlayerStatus.playing,
              position: Duration.zero,
              duration: null,
              shuffleEnabled: false,
              repeatMode: RepeatMode.off,
            ),
          ),
        );
        favoritesController.add({1});
        playlistsController.add(const []);
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.graphic_eq), findsOneWidget);
        expect(find.byIcon(Icons.favorite), findsNothing);
      },
    );

    testWidgets(
      'tapping the already-playing favorite navigates to the Player page '
      'without reloading the queue or restarting playback',
      (tester) async {
        await tester.pumpWidget(
          buildPage(
            currentPlayerState: PlayerState(
              queue: librarySongs,
              currentIndex: 0,
              status: PlayerStatus.playing,
              position: Duration.zero,
              duration: null,
              shuffleEnabled: false,
              repeatMode: RepeatMode.off,
            ),
          ),
        );
        favoritesController.add({1});
        playlistsController.add(const []);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Favorite Song'));
        await tester.pumpAndSettle();

        verifyNever(
          () => playerRepository.loadQueue(
            any(),
            initialIndex: any(named: 'initialIndex'),
          ),
        );
        verifyNever(() => playerRepository.play());
        expect(find.text('PLAYER PAGE'), findsOneWidget);
      },
    );
  });

  group('playlists section', () {
    testWidgets('shows the empty-state message when there are no playlists', (
      tester,
    ) async {
      await tester.pumpWidget(buildPage());
      favoritesController.add(const {});
      playlistsController.add(const []);
      await tester.pumpAndSettle();

      expect(find.text('No playlists yet.'), findsOneWidget);
    });

    testWidgets('renders each playlist by name', (tester) async {
      final playlist = Playlist(
        id: 5,
        name: 'Road Trip',
        createdAt: DateTime(2024),
      );

      await tester.pumpWidget(buildPage());
      favoritesController.add(const {});
      playlistsController.add([playlist]);
      await tester.pumpAndSettle();

      expect(find.text('Road Trip'), findsOneWidget);
    });

    testWidgets(
      'tapping the delete icon calls deletePlaylistUseCase with its id',
      (tester) async {
        when(() => repository.deletePlaylist(any())).thenAnswer((_) async {});
        final playlist = Playlist(
          id: 5,
          name: 'Road Trip',
          createdAt: DateTime(2024),
        );

        await tester.pumpWidget(buildPage());
        favoritesController.add(const {});
        playlistsController.add([playlist]);
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();

        verify(() => repository.deletePlaylist(5)).called(1);
      },
    );
  });

  group('create playlist dialog (FAB)', () {
    testWidgets('tapping the FAB opens the "New playlist" dialog', (
      tester,
    ) async {
      await tester.pumpWidget(buildPage());
      favoritesController.add(const {});
      playlistsController.add(const []);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('New playlist'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets(
      'tapping Cancel dismisses the dialog without creating a playlist',
      (tester) async {
        await tester.pumpWidget(buildPage());
        favoritesController.add(const {});
        playlistsController.add(const []);
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Ignored');
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(find.text('New playlist'), findsNothing);
        verifyNever(() => repository.createPlaylist(any()));
      },
    );

    testWidgets(
      'entering a name and tapping Create calls createPlaylistUseCase with '
      'the trimmed name',
      (tester) async {
        when(() => repository.createPlaylist(any())).thenAnswer((_) async => 9);

        await tester.pumpWidget(buildPage());
        favoritesController.add(const {});
        playlistsController.add(const []);
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '  Weekend Mix  ');
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        verify(() => repository.createPlaylist('Weekend Mix')).called(1);
      },
    );

    testWidgets(
      'tapping Create with a blank/whitespace-only name does not call '
      'createPlaylistUseCase',
      (tester) async {
        await tester.pumpWidget(buildPage());
        favoritesController.add(const {});
        playlistsController.add(const []);
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '   ');
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        verifyNever(() => repository.createPlaylist(any()));
      },
    );
  });

  group('overflow menu', () {
    testWidgets('tapping "File explorer" navigates to /explorer', (
      tester,
    ) async {
      await tester.pumpWidget(buildPage());
      favoritesController.add(const {});
      playlistsController.add(const []);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PopupMenuButton<void>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('File explorer'));
      await tester.pumpAndSettle();

      expect(find.text('EXPLORER PAGE'), findsOneWidget);
    });
  });
}
