/// Coarse playback status, per the `player` spec's own vocabulary
/// ("playing", "paused", "stopped").
///
/// Deliberately narrower than `just_audio`'s `ProcessingState` (which also
/// has `loading`/`buffering`/`completed`) — those are engine-internal
/// transients collapsed into [playing]/[paused]/[stopped] at the
/// datasource boundary, per ADR-002 isolation.
enum PlayerStatus { stopped, playing, paused }
