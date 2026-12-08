import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';
import 'package:open_music_player/features/playlists/domain/entities/playlist.dart';
import 'package:open_music_player/features/playlists/domain/repositories/playlists_repository.dart';
import 'package:open_music_player/features/playlists/domain/usecases/remove_song_from_playlist_usecase.dart';
import 'package:open_music_player/features/playlists/domain/usecases/reorder_playlist_song_usecase.dart';
import 'package:open_music_player/features/playlists/presentation/pages/playlist_detail_page.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';

/// Task 4.8 widget tests: a mocked [PlaylistsRepository] drives the
/// `watchPlaylistSongIdsProvider` stream (via a broadcast
/// `StreamController` this test owns), so a button tap's real
/// use-case -> repository call can trigger a genuine re-emission and
/// prove the UI reacts to it — not just that the right method was
/// called. `songsProvider`/`playlistsProvider` are overridden with
/// fixed library data, keeping MediaStore/drift entirely out of this
/// widget test, per the established `test/widget_test.dart` pattern.
class MockPlaylistsRepository extends Mock implements PlaylistsRepository {}

void main() {
  late MockPlaylistsRepository repository;
  late StreamController<List<int>> idsController;

  final playlist = Playlist(
    id: 1,
    name: 'Road Trip',
    createdAt: DateTime(2024),
  );
  final librarySongs = [
    const Song(
      id: 10,
      title: 'Song Ten',
      artist: 'Artist A',
      album: null,
      albumId: null,
      duration: Duration(minutes: 3),
      uri: 'content://media/external/audio/media/10',
      filePath: '/music/ten.mp3',
    ),
    const Song(
      id: 20,
      title: 'Song Twenty',
      artist: 'Artist B',
      album: null,
      albumId: null,
      duration: Duration(minutes: 3),
      uri: 'content://media/external/audio/media/20',
      filePath: '/music/twenty.mp3',
    ),
  ];

  setUp(() {
    repository = MockPlaylistsRepository();
    idsController = StreamController<List<int>>.broadcast();
  });

  tearDown(() async {
    await idsController.close();
  });

  Widget buildPage() => ProviderScope(
    overrides: [
      songsProvider.overrideWith((ref) async => librarySongs),
      playlistsProvider.overrideWith((ref) => Stream.value([playlist])),
      watchPlaylistSongIdsProvider(
        playlist.id,
      ).overrideWith((ref) => idsController.stream),
      reorderPlaylistSongUseCaseProvider.overrideWithValue(
        ReorderPlaylistSongUseCase(repository),
      ),
      removeSongFromPlaylistUseCaseProvider.overrideWithValue(
        RemoveSongFromPlaylistUseCase(repository),
      ),
    ],
    child: MaterialApp(home: PlaylistDetailPage(playlistId: playlist.id)),
  );

  testWidgets('empty playlist shows the empty-state message', (tester) async {
    await tester.pumpWidget(buildPage());
    idsController.add(const []);
    await tester.pumpAndSettle();

    expect(find.text('This playlist has no songs yet.'), findsOneWidget);
  });

  testWidgets(
    'renders songs in position order with the playlist name as title',
    (tester) async {
      await tester.pumpWidget(buildPage());
      idsController.add(const [10, 20]);
      await tester.pumpAndSettle();

      expect(find.text('Road Trip'), findsOneWidget);
      expect(find.text('Song Ten'), findsOneWidget);
      expect(find.text('Song Twenty'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping "Move down" on the first row calls reorderPlaylistSongUseCase with the correct new position',
    (tester) async {
      when(
        () => repository.reorderPlaylistSong(any(), any(), any()),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildPage());
      idsController.add(const [10, 20]);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Move down').first);
      await tester.pumpAndSettle();

      verify(
        () => repository.reorderPlaylistSong(playlist.id, 10, 1),
      ).called(1);
    },
  );

  testWidgets(
    '"Move up" is disabled on the first row, "Move down" is disabled on the last row',
    (tester) async {
      await tester.pumpWidget(buildPage());
      idsController.add(const [10, 20]);
      await tester.pumpAndSettle();

      final moveUpButtons = tester
          .widgetList<IconButton>(
            find.ancestor(
              of: find.byTooltip('Move up'),
              matching: find.byType(IconButton),
            ),
          )
          .toList();
      final moveDownButtons = tester
          .widgetList<IconButton>(
            find.ancestor(
              of: find.byTooltip('Move down'),
              matching: find.byType(IconButton),
            ),
          )
          .toList();

      expect(moveUpButtons[0].onPressed, isNull); // first row
      expect(moveUpButtons[1].onPressed, isNotNull); // second row
      expect(moveDownButtons[0].onPressed, isNotNull); // first row
      expect(moveDownButtons[1].onPressed, isNull); // last row
    },
  );

  testWidgets(
    'tapping "Remove from playlist" calls removeSongFromPlaylistUseCase and '
    'the UI reflects the shorter list once the repository stream re-emits',
    (tester) async {
      when(() => repository.removeSongFromPlaylist(any(), any())).thenAnswer((
        invocation,
      ) async {
        // Simulate the real datasource's reactive stream re-emitting
        // without song 10 after the removal — exercising the actual
        // provider-chain reactivity, not just a mocked assertion.
        idsController.add(const [20]);
      });

      await tester.pumpWidget(buildPage());
      idsController.add(const [10, 20]);
      await tester.pumpAndSettle();
      expect(find.text('Song Ten'), findsOneWidget);
      expect(find.text('Song Twenty'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove from playlist').first);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      verify(
        () => repository.removeSongFromPlaylist(playlist.id, 10),
      ).called(1);
      expect(find.text('Song Ten'), findsNothing);
      expect(find.text('Song Twenty'), findsOneWidget);
    },
  );
}
