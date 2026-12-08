/// Pure-Dart permission outcome, decoupled from any platform plugin's
/// status enum (e.g. `permission_handler`'s `PermissionStatus`).
///
/// Kept deliberately small — the `permissions` spec only distinguishes
/// three UI states: grantable-again, retry-capable denial, and
/// settings-only denial.
enum AppPermissionStatus {
  /// Permission is granted — the gated action may proceed.
  granted,

  /// Permission was denied but the OS dialog can still be re-invoked
  /// (first denial, "don't ask again" not checked).
  denied,

  /// Permission is permanently denied — the OS will no longer show its
  /// dialog. The UI MUST route to app settings instead of retrying.
  permanentlyDenied,
}
