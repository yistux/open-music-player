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
import 'package:open_music_player/features/library/presentation/widgets/song_list_view.dart';
import 'package:open_music_player/features/player/domain/entities/player_state.dart';
import 'package:open_music_player/features/player/domain/entities/player_status.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';
import 'package:open_music_player/features/playlists/domain/entities/playlist.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';

/// Widget tests for `SongListView` beyond what `library_page_test.dart`
/// already covers indirectly (basic data/empty rendering). Focuses on the
/// branches that test touches: the favorite toggle icon, the "add to
/// playlist" dialog, the error+retry branch, and the full `_playFrom`
/// tap-to-play flow (load queue -> request notification permission ->
/// play -> navigate to `/player`).
///
/// `playlistsRepositoryProvider` and `playerRepositoryProvider` are
/// overridden directly with mocks (repository-layer leaves), never the
/// datasource/platform leafs underneath — same convention as
/// `playlists_providers_test.dart`/`player_controls_test.dart`.
/// `permissionGatewayProvider` is overridden with a fake, same convention
/// as `library_page_test.dart`. A minimal two-route `GoRouter` stands in
/// for the real `app_router.dart` so `context.push('/player')` has
/// somewhere to go without touching `main.dart`.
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
  late MockPlaylistsRepository playlistsRepository;
  late MockPlayerRepository playerRepository;
  late _FakePermissionGateway permissionGateway;

  final songs = [
    const Song(
      id: 1,
      title: 'Song One',
      artist: 'Artist A',
      album: null,
      albumId: null,
      duration: Duration(minutes: 3),
      uri: 'content://media/external/audio/media/1',
      filePath: '/music/1.mp3',
    ),
    const Song(
      id: 2,
      title: 'Song Two',
      artist: 'Artist B',
      album: 'Album B',
      albumId: 2,
      duration: Duration(minutes: 4),
      uri: 'content://media/external/audio/media/2',
      filePath: '/music/2.mp3',
    ),
  ];

  setUpAll(() {
    registerFallbackValue(<Song>[]);
  });

  setUp(() {
    playlistsRepository = MockPlaylistsRepository();
    playerRepository = MockPlayerRepository();
    permissionGateway = _FakePermissionGateway();
  });

  Widget buildApp({
    required List<Song> librarySongs,
    Set<int> favoriteIds = const {},
    List<Playlist> playlists = const [],
    PlayerState? currentPlayerState,
  }) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: SongListView()),
        ),
        GoRoute(
          path: '/player',
          builder: (context, state) =>
              const Scaffold(body: Text('PLAYER PAGE')),
        ),
      ],
    );

    final container = ProviderContainer(
      overrides: [
        songsProvider.overrideWith((ref) async => librarySongs),
        favoritesProvider.overrideWith((ref) => Stream.value(favoriteIds)),
        playlistsProvider.overrideWith((ref) => Stream.value(playlists)),
        playlistsRepositoryProvider.overrideWithValue(playlistsRepository),
        playerRepositoryProvider.overrideWithValue(playerRepository),
        permissionGatewayProvider.overrideWithValue(permissionGateway),
        if (currentPlayerState != null)
          playerStateProvider.overrideWith(
            (ref) => Stream.value(currentPlayerState),
          ),
      ],
    );
    addTearDown(container.dispose);
    // `playlistsProvider` is `keepAlive: true`, but that alone doesn't help
    // a bare `ref.read(...future)` (as `SongListView`'s dialog does) if
    // NOTHING in the provider graph ever actively watches it — Riverpod
    // never delivers the stream's first emission without an active
    // listener "pumping" it, and the read hangs forever (not an error, a
    // genuine production bug fixed by watching it app-wide in `main.dart`).
    // `buildApp` here stands in for the real `App` widget without
    // rebuilding all of `main.dart`'s wiring, so it needs its own
    // equivalent listener.
    container.listen(playlistsProvider, (_, _) {});

    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  group('error state', () {
    testWidgets('shows the error message and a retry button', (tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: SongListView()),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            songsProvider.overrideWith((ref) async {
              throw Exception('scan failed');
            }),
            favoritesProvider.overrideWith((ref) => Stream.value(<int>{})),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('scan failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('favorite toggle', () {
    testWidgets('shows a filled heart for a favorited song, outline '
        'otherwise', (tester) async {
      await tester.pumpWidget(buildApp(librarySongs: songs, favoriteIds: {1}));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets(
      'tapping the favorite icon calls toggleFavoriteUseCase with the '
      "song's id",
      (tester) async {
        when(
          () => playlistsRepository.toggleFavorite(any()),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(buildApp(librarySongs: songs));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.favorite_border).first);
        await tester.pumpAndSettle();

        verify(() => playlistsRepository.toggleFavorite(1)).called(1);
      },
    );
  });

  group('add to playlist dialog', () {
    testWidgets('shows the "no playlists" message when there are none yet', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp(librarySongs: songs));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.playlist_add).first);
      await tester.pumpAndSettle();

      expect(
        find.text('No playlists yet — create one from the Playlists tab.'),
        findsOneWidget,
      );
    });

    testWidgets('selecting a playlist calls addSongToPlaylistUseCase with the '
        "playlist's and song's ids, then closes the dialog", (tester) async {
      when(
        () => playlistsRepository.addSongToPlaylist(any(), any()),
      ).thenAnswer((_) async {});
      final playlist = Playlist(
        id: 7,
        name: 'Road Trip',
        createdAt: DateTime(2024),
      );

      await tester.pumpWidget(
        buildApp(librarySongs: songs, playlists: [playlist]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.playlist_add).first);
      await tester.pumpAndSettle();
      expect(find.text('Road Trip'), findsOneWidget);

      await tester.tap(find.text('Road Trip'));
      await tester.pumpAndSettle();

      verify(() => playlistsRepository.addSongToPlaylist(7, 1)).called(1);
      expect(find.text('Add to playlist'), findsNothing);
    });

    testWidgets('tapping Cancel closes the dialog without adding the song', (
      tester,
    ) async {
      final playlist = Playlist(
        id: 7,
        name: 'Road Trip',
        createdAt: DateTime(2024),
      );

      await tester.pumpWidget(
        buildApp(librarySongs: songs, playlists: [playlist]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.playlist_add).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Add to playlist'), findsNothing);
      verifyNever(() => playlistsRepository.addSongToPlaylist(any(), any()));
    });
  });

  group('tap-to-play flow (_playFrom)', () {
    testWidgets(
      'tapping a song loads the full list as the queue (tapped song as the '
      'initial index), requests the notification permission, starts '
      'playback and navigates to the Player page',
      (tester) async {
        when(
          () => playerRepository.loadQueue(
            any(),
            initialIndex: any(named: 'initialIndex'),
          ),
        ).thenAnswer((_) async {});
        when(() => playerRepository.play()).thenAnswer((_) async {});

        await tester.pumpWidget(buildApp(librarySongs: songs));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Song Two'));
        await tester.pumpAndSettle();

        verify(
          () => playerRepository.loadQueue(songs, initialIndex: 1),
        ).called(1);
        expect(permissionGateway.notificationRequestCount, 1);
        verify(() => playerRepository.play()).called(1);
        expect(find.text('PLAYER PAGE'), findsOneWidget);
      },
    );

    testWidgets('requests the notification permission only once across two '
        'consecutive plays in the same session', (tester) async {
      when(
        () => playerRepository.loadQueue(
          any(),
          initialIndex: any(named: 'initialIndex'),
        ),
      ).thenAnswer((_) async {});
      when(() => playerRepository.play()).thenAnswer((_) async {});

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: SongListView()),
          ),
          GoRoute(
            path: '/player',
            builder: (context, state) =>
                const Scaffold(body: Text('PLAYER PAGE')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            songsProvider.overrideWith((ref) async => songs),
            favoritesProvider.overrideWith((ref) => Stream.value(<int>{})),
            playlistsProvider.overrideWith((ref) => Stream.value(const [])),
            playlistsRepositoryProvider.overrideWithValue(playlistsRepository),
            playerRepositoryProvider.overrideWithValue(playerRepository),
            permissionGatewayProvider.overrideWithValue(permissionGateway),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Song One'));
      await tester.pumpAndSettle();
      expect(find.text('PLAYER PAGE'), findsOneWidget);

      router.go('/');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Song Two'));
      await tester.pumpAndSettle();

      expect(permissionGateway.notificationRequestCount, 1);
    });
  });

  group('currently-playing song', () {
    testWidgets('is highlighted in the list with a graphic_eq icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          librarySongs: songs,
          currentPlayerState: const PlayerState(
            queue: [
              Song(
                id: 2,
                title: 'Song Two',
                artist: 'Artist B',
                album: 'Album B',
                albumId: 2,
                duration: Duration(minutes: 4),
                uri: 'content://media/external/audio/media/2',
                filePath: '/music/2.mp3',
              ),
            ],
            currentIndex: 0,
            status: PlayerStatus.playing,
            position: Duration.zero,
            duration: null,
            shuffleEnabled: false,
            repeatMode: RepeatMode.off,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.graphic_eq), findsOneWidget);
      expect(find.byIcon(Icons.music_note), findsOneWidget);
    });

    testWidgets('tapping the already-playing song navigates to the Player page '
        'without reloading the queue or restarting playback', (tester) async {
      await tester.pumpWidget(
        buildApp(
          librarySongs: songs,
          currentPlayerState: const PlayerState(
            queue: [
              Song(
                id: 2,
                title: 'Song Two',
                artist: 'Artist B',
                album: 'Album B',
                albumId: 2,
                duration: Duration(minutes: 4),
                uri: 'content://media/external/audio/media/2',
                filePath: '/music/2.mp3',
              ),
            ],
            currentIndex: 0,
            status: PlayerStatus.playing,
            position: Duration.zero,
            duration: null,
            shuffleEnabled: false,
            repeatMode: RepeatMode.off,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Song Two'));
      await tester.pumpAndSettle();

      verifyNever(
        () => playerRepository.loadQueue(
          any(),
          initialIndex: any(named: 'initialIndex'),
        ),
      );
      verifyNever(() => playerRepository.play());
      expect(find.text('PLAYER PAGE'), findsOneWidget);
    });
  });
}
