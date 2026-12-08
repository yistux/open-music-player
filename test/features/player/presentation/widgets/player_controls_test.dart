import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/player/domain/entities/player_state.dart';
import 'package:open_music_player/features/player/domain/entities/player_status.dart';
import 'package:open_music_player/features/player/domain/entities/repeat_mode.dart';
import 'package:open_music_player/features/player/domain/repositories/player_repository.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';
import 'package:open_music_player/features/player/presentation/widgets/player_controls.dart';

/// Widget tests for `PlayerControls`. `playerRepositoryProvider` is
/// overridden directly with a mock, so nothing in the override graph ever
/// constructs the real `justAudioDataSourceProvider` (a live `AudioPlayer`,
/// which touches a platform channel) — same strategy as
/// `library_page_test.dart`'s permission-gateway override.
class MockPlayerRepository extends Mock implements PlayerRepository {}

void main() {
  late MockPlayerRepository repository;

  final song = const Song(
    id: 1,
    title: 'Test Song',
    artist: 'Test Artist',
    album: 'Test Album',
    albumId: 1,
    duration: Duration(minutes: 3),
    uri: 'content://media/external/audio/media/1',
    filePath: '/music/test.mp3',
  );

  PlayerState stateWith({
    required PlayerStatus status,
    bool shuffleEnabled = false,
    RepeatMode repeatMode = RepeatMode.off,
    Duration position = Duration.zero,
  }) => PlayerState(
    queue: [song],
    currentIndex: 0,
    status: status,
    position: position,
    duration: song.duration,
    shuffleEnabled: shuffleEnabled,
    repeatMode: repeatMode,
  );

  Future<void> pumpControls(WidgetTester tester, PlayerState state) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [playerRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: Scaffold(body: PlayerControls(state: state)),
        ),
      ),
    );
  }

  setUpAll(() {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(RepeatMode.off);
  });

  setUp(() {
    repository = MockPlayerRepository();
    when(() => repository.play()).thenAnswer((_) async {});
    when(() => repository.pause()).thenAnswer((_) async {});
    when(() => repository.next()).thenAnswer((_) async {});
    when(() => repository.previous()).thenAnswer((_) async {});
    when(() => repository.seek(any())).thenAnswer((_) async {});
    when(() => repository.setShuffleEnabled(any())).thenAnswer((_) async {});
    when(() => repository.setRepeatMode(any())).thenAnswer((_) async {});
  });

  testWidgets(
    'shows "Nothing is playing" and no controls when there is no current song',
    (tester) async {
      await pumpControls(tester, const PlayerState.initial());

      expect(find.text('Nothing is playing.'), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
      expect(find.byIcon(Icons.play_arrow), findsNothing);
    },
  );

  testWidgets('renders the current song title and artist', (tester) async {
    await pumpControls(tester, stateWith(status: PlayerStatus.paused));

    expect(find.text('Test Song'), findsOneWidget);
    expect(find.text('Test Artist'), findsOneWidget);
  });

  group('play/pause toggle', () {
    testWidgets(
      'shows the play icon when paused, and tapping it calls repository.play',
      (tester) async {
        await pumpControls(tester, stateWith(status: PlayerStatus.paused));

        expect(find.byIcon(Icons.play_arrow), findsOneWidget);
        expect(find.byIcon(Icons.pause), findsNothing);

        await tester.tap(find.byIcon(Icons.play_arrow));
        await tester.pump();

        verify(() => repository.play()).called(1);
        verifyNever(() => repository.pause());
      },
    );

    testWidgets(
      'shows the pause icon when playing, and tapping it calls repository.pause',
      (tester) async {
        await pumpControls(tester, stateWith(status: PlayerStatus.playing));

        expect(find.byIcon(Icons.pause), findsOneWidget);
        expect(find.byIcon(Icons.play_arrow), findsNothing);

        await tester.tap(find.byIcon(Icons.pause));
        await tester.pump();

        verify(() => repository.pause()).called(1);
        verifyNever(() => repository.play());
      },
    );
  });

  group('next/previous', () {
    testWidgets('tapping next calls repository.next', (tester) async {
      await pumpControls(tester, stateWith(status: PlayerStatus.playing));

      await tester.tap(find.byIcon(Icons.skip_next));
      await tester.pump();

      verify(() => repository.next()).called(1);
    });

    testWidgets('tapping previous calls repository.previous', (tester) async {
      await pumpControls(tester, stateWith(status: PlayerStatus.playing));

      await tester.tap(find.byIcon(Icons.skip_previous));
      await tester.pump();

      verify(() => repository.previous()).called(1);
    });
  });

  group('shuffle toggle', () {
    testWidgets(
      'tapping shuffle when disabled calls repository.setShuffleEnabled(true)',
      (tester) async {
        await pumpControls(tester, stateWith(status: PlayerStatus.playing));

        await tester.tap(find.byIcon(Icons.shuffle));
        await tester.pump();

        verify(() => repository.setShuffleEnabled(true)).called(1);
      },
    );

    testWidgets(
      'tapping shuffle when enabled calls repository.setShuffleEnabled(false)',
      (tester) async {
        await pumpControls(
          tester,
          stateWith(status: PlayerStatus.playing, shuffleEnabled: true),
        );

        await tester.tap(find.byIcon(Icons.shuffle));
        await tester.pump();

        verify(() => repository.setShuffleEnabled(false)).called(1);
      },
    );
  });

  group('repeat toggle', () {
    testWidgets(
      'shows the plain repeat icon for off/all, and repeat_one for one',
      (tester) async {
        await pumpControls(
          tester,
          stateWith(status: PlayerStatus.playing, repeatMode: RepeatMode.one),
        );

        expect(find.byIcon(Icons.repeat_one), findsOneWidget);
        expect(find.byIcon(Icons.repeat), findsNothing);
      },
    );

    testWidgets('tapping repeat cycles off -> all', (tester) async {
      await pumpControls(tester, stateWith(status: PlayerStatus.playing));

      await tester.tap(find.byIcon(Icons.repeat));
      await tester.pump();

      verify(() => repository.setRepeatMode(RepeatMode.all)).called(1);
    });

    testWidgets('tapping repeat cycles all -> one', (tester) async {
      await pumpControls(
        tester,
        stateWith(status: PlayerStatus.playing, repeatMode: RepeatMode.all),
      );

      await tester.tap(find.byIcon(Icons.repeat));
      await tester.pump();

      verify(() => repository.setRepeatMode(RepeatMode.one)).called(1);
    });

    testWidgets('tapping repeat cycles one -> off', (tester) async {
      await pumpControls(
        tester,
        stateWith(status: PlayerStatus.playing, repeatMode: RepeatMode.one),
      );

      await tester.tap(find.byIcon(Icons.repeat_one));
      await tester.pump();

      verify(() => repository.setRepeatMode(RepeatMode.off)).called(1);
    });
  });

  group('seek bar', () {
    testWidgets(
      'dragging the slider calls repository.seek with the new position',
      (tester) async {
        await pumpControls(
          tester,
          stateWith(
            status: PlayerStatus.playing,
            position: const Duration(seconds: 30),
          ),
        );

        // Directly invokes the Slider's onChanged callback — the widget's
        // own logic under test is "what does the seek bar call", not
        // Flutter's own drag-gesture-to-value math.
        final slider = tester.widget<Slider>(find.byType(Slider));
        slider.onChanged!(90000);
        await tester.pump();

        verify(
          () => repository.seek(const Duration(milliseconds: 90000)),
        ).called(1);
      },
    );

    testWidgets('slider max falls back to 1 when duration is zero, avoiding a '
        'divide-by-zero range error', (tester) async {
      await pumpControls(
        tester,
        PlayerState(
          queue: [song.copyWithZeroDuration()],
          currentIndex: 0,
          status: PlayerStatus.playing,
          position: Duration.zero,
          duration: Duration.zero,
          shuffleEnabled: false,
          repeatMode: RepeatMode.off,
        ),
      );

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.max, 1);
    });
  });

  group('elapsed/total duration labels', () {
    testWidgets('shows mm:ss for the current position and total duration', (
      tester,
    ) async {
      await pumpControls(
        tester,
        stateWith(
          status: PlayerStatus.playing,
          position: const Duration(minutes: 1, seconds: 5),
        ),
      );

      expect(find.text('01:05'), findsOneWidget);
      expect(find.text('03:00'), findsOneWidget);
    });

    testWidgets('clamps the position label to the total duration when '
        'position overshoots it', (tester) async {
      await pumpControls(
        tester,
        stateWith(
          status: PlayerStatus.playing,
          position: const Duration(minutes: 5),
        ),
      );

      expect(find.text('03:00'), findsNWidgets(2));
    });
  });
}

extension on Song {
  /// Builds a copy with a zero `Duration` — `Song` has no `copyWith` of its
  /// own (plain domain entity, not freezed), so this test-only helper
  /// avoids re-typing every field at each call site above.
  Song copyWithZeroDuration() => Song(
    id: id,
    title: title,
    artist: artist,
    album: album,
    albumId: albumId,
    duration: Duration.zero,
    uri: uri,
    filePath: filePath,
  );
}
