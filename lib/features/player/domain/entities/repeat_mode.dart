/// The three repeat modes required by the `player` spec.
///
/// Maps 1:1 to `just_audio`'s `LoopMode` (off/one/all), but defined here in
/// domain terms so `just_audio` types never leak past the datasource, per
/// ADR-002 isolation.
enum RepeatMode { off, one, all }
