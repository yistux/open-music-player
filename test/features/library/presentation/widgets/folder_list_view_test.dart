import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:open_music_player/features/library/domain/entities/library_folder.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';
import 'package:open_music_player/features/library/presentation/widgets/folder_list_view.dart';

/// Widget tests for `FolderListView`: the main Library entry point, which
/// lists folders (`foldersProvider`) rather than a single flat song list
/// — see `library_page.dart`'s doc comment for why.
void main() {
  Widget buildApp({required List<dynamic> overrides}) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: FolderListView()),
        ),
        GoRoute(
          path: '/library/folders/:path',
          builder: (context, state) => Scaffold(
            body: Text(
              'FOLDER: ${Uri.decodeComponent(state.pathParameters['path']!)}',
            ),
          ),
        ),
      ],
    );
    return ProviderScope(
      overrides: overrides.cast(),
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('shows the empty-state message when there are no folders', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        overrides: [foldersProvider.overrideWith((ref) async => const [])],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No folders found on this device.'), findsOneWidget);
  });

  testWidgets('renders each folder by name with its song count', (
    tester,
  ) async {
    final folders = [
      const LibraryFolder(
        path: '/music/Road Trip',
        name: 'Road Trip',
        songs: [
          Song(
            id: 1,
            title: 'Song One',
            artist: 'Artist A',
            album: null,
            albumId: null,
            duration: Duration(minutes: 3),
            uri: 'content://media/external/audio/media/1',
            filePath: '/music/Road Trip/1.mp3',
          ),
        ],
      ),
    ];

    await tester.pumpWidget(
      buildApp(
        overrides: [foldersProvider.overrideWith((ref) async => folders)],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Road Trip'), findsOneWidget);
    expect(find.text('1 songs'), findsOneWidget);
  });

  testWidgets('tapping a folder navigates to /library/folders/:path with the '
      'url-encoded path', (tester) async {
    final folders = [
      const LibraryFolder(
        path: '/music/Road Trip',
        name: 'Road Trip',
        songs: [],
      ),
    ];

    await tester.pumpWidget(
      buildApp(
        overrides: [foldersProvider.overrideWith((ref) async => folders)],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Road Trip'));
    await tester.pumpAndSettle();

    expect(find.text('FOLDER: /music/Road Trip'), findsOneWidget);
  });

  testWidgets('shows the error message and a retry button', (tester) async {
    await tester.pumpWidget(
      buildApp(
        overrides: [
          foldersProvider.overrideWith((ref) async {
            throw Exception('scan failed');
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('scan failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
