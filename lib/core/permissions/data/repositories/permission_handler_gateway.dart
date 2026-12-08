import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
// Imported a second time, aliased, ONLY to reach the top-level
// `openAppSettings()` function from inside this class's own
// `openAppSettings()` override below. Dart resolves a bare call to an
// instance member of the same name before the top-level one, so an
// unqualified call inside the method would recurse into itself forever.
// Same naming-collision category as Phase 2's `hide PlayerState`/
// `as entities` fixes — documented, not silent.
import 'package:permission_handler/permission_handler.dart' as ph;

import '../../domain/entities/app_permission_status.dart';
import '../../domain/repositories/permission_gateway.dart';

/// [PermissionGateway] implementation backed by `permission_handler`
/// (ADR-004).
///
/// Android version branching for [requestAudioPermission] and
/// [checkAudioPermissionStatus] used to be inferred from
/// `Permission.audio.status` (relying on the undocumented-for-this-purpose
/// fact that a dangerous permission not applicable to the running OS
/// version auto-resolves to [PermissionStatus.granted] the moment it's
/// checked). That signal is ambiguous: once `READ_MEDIA_AUDIO` is
/// genuinely granted on API 33+, `.status` reads `granted` for the exact
/// same reason as "not applicable on this OS" — found empirically on a
/// real API 36 emulator (task 4.2), where `checkAudioPermissionStatus`
/// incorrectly fell back to the legacy, manifest-excluded
/// `Permission.storage` and reported denied forever after a real grant.
///
/// Fixed by reading `Build.VERSION.SDK_INT` directly via `device_info_plus`
/// instead of inferring it from permission state.
final class PermissionHandlerGateway implements PermissionGateway {
  const PermissionHandlerGateway();

  static int? _cachedSdkInt;

  Future<bool> _targetsLegacyStorage() async {
    final cachedSdkInt = _cachedSdkInt;
    final sdkInt =
        cachedSdkInt ??
        (_cachedSdkInt = (await DeviceInfoPlugin().androidInfo).version.sdkInt);
    return sdkInt < 33;
  }

  @override
  Future<AppPermissionStatus> requestAudioPermission() async {
    final status = await _targetsLegacyStorage()
        ? await Permission.storage.request()
        : await Permission.audio.request();

    return _toAppPermissionStatus(status);
  }

  @override
  Future<AppPermissionStatus> checkAudioPermissionStatus() async {
    final status = await _targetsLegacyStorage()
        ? await Permission.storage.status
        : await Permission.audio.status;

    return _toAppPermissionStatus(status);
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return _toAppPermissionStatus(status);
  }

  @override
  Future<bool> openAppSettings() => ph.openAppSettings();

  @override
  Future<AppPermissionStatus> requestManageExternalStoragePermission() async {
    final status = await Permission.manageExternalStorage.request();
    return _toAppPermissionStatus(status);
  }

  @override
  Future<AppPermissionStatus>
  checkManageExternalStoragePermissionStatus() async {
    final status = await Permission.manageExternalStorage.status;
    return _toAppPermissionStatus(status);
  }

  AppPermissionStatus _toAppPermissionStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return AppPermissionStatus.granted;
    }
    if (status.isPermanentlyDenied) {
      return AppPermissionStatus.permanentlyDenied;
    }
    return AppPermissionStatus.denied;
  }
}
