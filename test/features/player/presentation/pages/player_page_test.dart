import 'dart:async';

import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/player/domain/entities/player_state.dart';
import 'package:open_music_player/features/player/domain/entities/player_status.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';
import 'package:open_music_player/features/player/presentation/pages/player_page.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';

/// Widget tests for `PlayerPage` itself — the three `playerStateProvider`
/// `AsyncValue` branches (loading/data/error) and that it hands the
/// resolved state off to `PlayerControls` (whose own rendering/interaction
/// logic is already covered in depth by `player_controls_test.dart`).
///
/// `playerStateProvider` (a `@Riverpod(keepAlive: true) Stream<PlayerState>`
/// generator) is overridden directly here, same convention as
/// `playlist_detail_page_test.dart` overriding `playlistsProvider` — this
/// keeps the test about "what does `PlayerPage` render for each
/// `AsyncValue` state", not about the generator's own seed-then-forward
/// behavior (already unit-tested in `player_providers_test.dart`). Doing
/// this via `playerRepositoryProvider` instead (forwarding errors through a
/// single-subscription `StreamController`) was tried first and triggers a
/// spurious extra resubscription inside a widget tree
/// ("Bad state: Stream has already been listened to.") that masks the
/// injected error — not present in a bare `ProviderContainer` test, so
/// overriding the leaf the page actually watches avoids that entirely.
void main() {
  final song = const Song(
    id: 1,
    title: 'Now Playing Song',
    artist: 'Now Playing Artist',
    album: 'Album',
    albumId: 1,
    duration: Duration(minutes: 3),
    uri: 'content://media/external/audio/media/1',
    filePath: '/music/test.mp3',
  );

  Widget buildPage(Stream<PlayerState> Function(Ref ref) override) =>
      ProviderScope(
        overrides: [playerStateProvider.overrideWith(override)],
        child: const MaterialApp(home: PlayerPage()),
      );

  testWidgets('shows a loading indicator while playerState is loading', (
    tester,
  ) async {
    final controller = StreamController<PlayerState>();
    addTearDown(controller.close);

    await tester.pumpWidget(buildPage((ref) => controller.stream));
    // Deliberately not pumpAndSettle: the controller never emits, so the
    // provider stays in AsyncLoading forever — pumpAndSettle would hang.
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows an error view when playerState emits an error', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildPage((ref) => Stream.error(Exception('engine failure'))),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('engine failure'), findsOneWidget);
  });

  testWidgets(
    'renders PlayerControls with the current song once playerState resolves',
    (tester) async {
      await tester.pumpWidget(
        buildPage(
          (ref) => Stream.value(
            PlayerState(
              queue: [song],
              currentIndex: 0,
              status: PlayerStatus.playing,
              position: Duration.zero,
              duration: song.duration,
              shuffleEnabled: false,
              repeatMode: RepeatMode.off,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Now Playing Song'), findsOneWidget);
      expect(find.text('Now Playing Artist'), findsOneWidget);
      expect(find.text('Nothing is playing.'), findsNothing);
    },
  );
}
