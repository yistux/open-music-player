import '../entities/app_permission_status.dart';

/// Gateway for all runtime permissions the app needs.
///
/// Two named methods, never a single generic "request permissions" call —
/// per ADR-005: audio access and the playback notification are different
/// permissions with different trigger points (Library entry vs. first
/// play), and must stay auditable as such.
abstract class PermissionGateway {
  /// Requests the platform-appropriate audio-read permission
  /// (`READ_MEDIA_AUDIO` on Android 13+, legacy `READ_EXTERNAL_STORAGE`
  /// below that), per the `permissions` spec.
  Future<AppPermissionStatus> requestAudioPermission();

  /// Requests `POST_NOTIFICATIONS` (Android 13+), to be called lazily
  /// right before starting the foreground service for the first time in
  /// a session — never bundled into [requestAudioPermission].
  Future<AppPermissionStatus> requestNotificationPermission();

  /// Passively checks the current audio-read permission status, WITHOUT
  /// invoking the OS permission dialog.
  ///
  /// Added in Phase 2 (task 2.2) — not anticipated by ADR-005's original
  /// "two named methods" framing (which was about *request* triggers, not
  /// status probes). Needed so `library` can gate every scan on current
  /// status, including re-checking on each call to detect permission
  /// revoked mid-session via system settings, per the `library` spec's
  /// "Permission revoked mid-session" scenario.
  Future<AppPermissionStatus> checkAudioPermissionStatus();

  /// Opens the device's app-settings screen for this app.
  ///
  /// Added in Phase 3 (task 3.2) — not anticipated by ADR-005's original
  /// two-method framing, same category of justified extension as
  /// [checkAudioPermissionStatus]. Required by the `permissions` spec's
  /// "Permanently Denied Flow": once permanently denied, the OS will no
  /// longer honor an in-app request dialog, so the UI MUST route here
  /// instead of calling [requestAudioPermission] again.
  Future<bool> openAppSettings();

  /// Requests `MANAGE_EXTERNAL_STORAGE` — the "Allow access to all files"
  /// Settings toggle backing the `file_explorer` feature's fallback
  /// real-filesystem browser. Distinct from [requestAudioPermission]
  /// (which only grants MediaStore-indexed audio reads): this is the
  /// broader, manually-installed-app-only permission needed to list
  /// arbitrary directories via `dart:io` when MediaStore scanning fails.
  Future<AppPermissionStatus> requestManageExternalStoragePermission();

  /// Passively checks `MANAGE_EXTERNAL_STORAGE` status, WITHOUT invoking
  /// the OS settings screen. Same "check vs. request" split as
  /// [checkAudioPermissionStatus]/[requestAudioPermission].
  Future<AppPermissionStatus> checkManageExternalStoragePermissionStatus();
}
