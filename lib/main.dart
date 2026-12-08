import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/themes/app_theme.dart';
import 'features/player/data/datasources/audio_service_bootstrap.dart';
import 'features/player/presentation/providers/player_providers.dart';
import 'features/playlists/presentation/providers/history_recorder_provider.dart';
import 'features/playlists/presentation/providers/playlists_providers.dart';

// coverage:ignore-start
// `initAudioService()` must run before `runApp()` — see
// `audio_service_bootstrap.dart`'s doc for why (just_audio_background's
// own `AudioService.init()` contract).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initAudioService();
  runApp(const ProviderScope(child: App()));
}
// coverage:ignore-end

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    // Eagerly started here (not lazily from some deep widget) because a
    // Riverpod provider nobody ever reads/watches is never constructed —
    // audio-focus handling (background-playback spec) must run for the
    // whole app session, not just while the Player page happens to be
    // mounted.
    ref.watch(audioFocusHandlerProvider);
    // Task 4.9, same "never constructed if nobody watches it" reasoning —
    // history recording must listen for the whole app session, not just
    // while the Player page is mounted.
    ref.watch(historyRecorderProvider);
    // Bugfix (2026-11-29): `playlistsProvider` is `keepAlive: true`, and
    // `SongListView`'s "Add to playlist" dialog reads it via a bare
    // `ref.read(playlistsProvider.future)` with no watcher of its own. If
    // nothing else in the provider graph is actively watching it — e.g. the
    // user taps "Add to playlist" before ever visiting the Playlists tab,
    // whose page is the only other `ref.watch` call site and is a lazily
    // built go_router route — that bare read can hang forever: Riverpod
    // never delivers the stream's first emission without an active listener
    // "pumping" it, confirmed empirically (no timeout, no error, just never
    // resolves). Watching it here keeps it always pumped for the whole app
    // session, same reasoning as the two providers above.
    ref.watch(playlistsProvider);

    return MaterialApp.router(
      title: 'Open Music Player',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
