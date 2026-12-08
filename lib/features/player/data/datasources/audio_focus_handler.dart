import 'dart:async';

import 'package:audio_session/audio_session.dart';

/// Wraps `audio_session` to pause playback on audio-focus loss (e.g. an
/// incoming call) and when the audio route becomes "noisy" (e.g.
/// headphones unplugged), per the `background-playback` spec.
///
/// Deliberately does NOT auto-resume when an interruption ends — resuming
/// automatically after, say, a phone call could surprise the user in a
/// way a manual resume doesn't. This is a documented implementation
/// choice, not an oversight.
///
/// "Lost-session detection on app resume" (also part of task 2.6) is
/// satisfied structurally by `PlayerState.initial()`: a resumed app with
/// no active native playback session naturally reports that snapshot.
/// The actual `AppLifecycleState.resumed` listener is UI-layer wiring,
/// deferred to Phase 3 (needs a `WidgetsBindingObserver` + presentation
/// provider, out of this phase's scope).
class AudioFocusHandler {
  AudioFocusHandler(this._onPause);

  /// Called whenever playback should pause due to focus loss or a noisy
  /// route. Takes a callback rather than a `PlayerDataSource`/
  /// `PlayerRepository` directly so this class stays independently
  /// unit-testable.
  final Future<void> Function() _onPause;

  StreamSubscription<AudioInterruptionEvent>? _interruptionSubscription;
  StreamSubscription<void>? _becomingNoisySubscription;

  /// Configures the session for music playback and starts listening.
  /// Must be called once at startup, after [initAudioService].
  Future<void> init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    _interruptionSubscription = session.interruptionEventStream.listen((event) {
      if (event.begin) {
        _onPause();
      }
    });

    _becomingNoisySubscription = session.becomingNoisyEventStream.listen(
      (_) => _onPause(),
    );
  }

  Future<void> dispose() async {
    await _interruptionSubscription?.cancel();
    await _becomingNoisySubscription?.cancel();
  }
}
