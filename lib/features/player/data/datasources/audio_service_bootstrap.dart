import 'package:just_audio_background/just_audio_background.dart';

/// Must be called exactly once, before `runApp()`, per
/// `just_audio_background`'s own contract (it calls
/// `AudioService.init()` internally, which is a process-wide
/// singleton init — see `just_audio_datasource.dart`'s class doc for why
/// this project does NOT also register a custom `AudioServiceHandler`).
///
/// Touches `main.dart` and `AndroidManifest.xml`/`MainActivity.kt` — a
/// deliberate, documented Phase 2 exception to "Phase 2 doesn't wire
/// entry points": without this bootstrap, the background-playback
/// feature code built in this phase is unreachable, so the touch is
/// necessary scope, not scope-creep.
Future<void> initAudioService() {
  return JustAudioBackground.init(
    androidNotificationChannelId: 'com.openmusicplayer.channel.audio',
    androidNotificationChannelName: 'Playback',
    androidNotificationOngoing: true,
  );
}
