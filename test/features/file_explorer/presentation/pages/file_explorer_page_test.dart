import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';
import 'package:open_music_player/features/file_explorer/domain/entities/file_explorer_entry.dart';
import 'package:open_music_player/features/file_explorer/domain/repositories/file_explorer_repository.dart';
import 'package:open_music_player/features/file_explorer/presentation/pages/file_explorer_page.dart';
import 'package:open_music_player/features/file_explorer/presentation/providers/file_explorer_providers.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';

class MockFileExplorerRepository extends Mock
    implements FileExplorerRepository {}

class MockPlayerRepository extends Mock implements PlayerRepository {}

class _FakePermissionGateway implements PermissionGateway {
  _FakePermissionGateway(this._storageStatus);

  final AppPermissionStatus _storageStatus;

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
  checkManageExternalStoragePermissionStatus() async => _storageStatus;
}

void main() {
  late MockFileExplorerRepository repository;
  late MockPlayerRepository playerRepository;

  setUpAll(() {
    registerFallbackValue(<Song>[]);
  });

  setUp(() {
    repository = MockFileExplorerRepository();
    playerRepository = MockPlayerRepository();
    when(() => repository.rootPath).thenReturn('/storage/emulated/0');
  });

  Widget buildPage({
    AppPermissionStatus storageStatus = AppPermissionStatus.granted,
  }) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              FileExplorerPage(path: state.uri.queryParameters['path']),
        ),
        GoRoute(
          path: '/explorer',
          builder: (context, state) =>
              FileExplorerPage(path: state.uri.queryParameters['path']),
        ),
        GoRoute(
          path: '/player',
          builder: (context, state) =>
              const Scaffold(body: Text('PLAYER PAGE')),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        fileExplorerRepositoryProvider.overrideWithValue(repository),
        permissionGatewayProvider.overrideWithValue(
          _FakePermissionGateway(storageStatus),
        ),
        playerRepositoryProvider.overrideWithValue(playerRepository),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('shows the storage access gate when permission is not granted', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildPage(storageStatus: AppPermissionStatus.denied),
    );
    await tester.pumpAndSettle();

    expect(find.text('Browse files'), findsOneWidget);
    expect(find.text('Grant access'), findsOneWidget);
  });

  testWidgets('lists folders and audio files once granted', (tester) async {
    when(() => repository.listDirectory('/storage/emulated/0')).thenAnswer(
      (_) async => const [
        FileExplorerEntry(path: '/music', name: 'Music', isDirectory: true),
        FileExplorerEntry(
          path: '/song.mp3',
          name: 'song.mp3',
          isDirectory: false,
        ),
      ],
    );

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(find.text('Music'), findsOneWidget);
    expect(find.text('song.mp3'), findsOneWidget);
    expect(find.byIcon(Icons.folder), findsOneWidget);
    expect(find.byIcon(Icons.music_note), findsOneWidget);
  });

  testWidgets('tapping a folder navigates deeper with the child path', (
    tester,
  ) async {
    when(() => repository.listDirectory('/storage/emulated/0')).thenAnswer(
      (_) async => const [
        FileExplorerEntry(
          path: '/storage/emulated/0/Music',
          name: 'Music',
          isDirectory: true,
        ),
      ],
    );
    when(
      () => repository.listDirectory('/storage/emulated/0/Music'),
    ).thenAnswer((_) async => const []);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Music'));
    await tester.pumpAndSettle();

    expect(find.text('Music'), findsOneWidget); // AppBar title now
    expect(find.text('This folder is empty.'), findsOneWidget);
  });

  testWidgets(
    'tapping an audio file plays it ad-hoc and navigates to the Player page',
    (tester) async {
      when(() => repository.listDirectory('/storage/emulated/0')).thenAnswer(
        (_) async => const [
          FileExplorerEntry(
            path: '/music/song.mp3',
            name: 'song.mp3',
            isDirectory: false,
          ),
        ],
      );
      when(
        () => playerRepository.loadQueue(
          any(),
          initialIndex: any(named: 'initialIndex'),
        ),
      ).thenAnswer((_) async {});
      when(() => playerRepository.play()).thenAnswer((_) async {});

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      await tester.tap(find.text('song.mp3'));
      await tester.pumpAndSettle();

      final captured = verify(
        () => playerRepository.loadQueue(
          captureAny(),
          initialIndex: any(named: 'initialIndex'),
        ),
      ).captured.single;
      expect(captured, hasLength(1));
      expect(captured.single.id, -1);
      expect(captured.single.filePath, '/music/song.mp3');
      verify(() => playerRepository.play()).called(1);
      expect(find.text('PLAYER PAGE'), findsOneWidget);
    },
  );
}
