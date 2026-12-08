import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/permission_handler_gateway.dart';
import '../../domain/entities/app_permission_status.dart';
import '../../domain/repositories/permission_gateway.dart';

part 'permission_providers.g.dart';

/// Singleton gateway instance — cheap, stateless, kept alive for the app's
/// lifetime so every feature shares one [PermissionGateway].
@Riverpod(keepAlive: true)
PermissionGateway permissionGateway(Ref ref) =>
    const PermissionHandlerGateway();

/// Presentation-only wrapper around [AppPermissionStatus].
///
/// [AppPermissionStatus] alone cannot distinguish "never asked yet" (the
/// `permissions` spec's "show rationale before the OS dialog" scenario)
/// from "asked once, denied" (the "show retry" scenario) — both map to
/// [AppPermissionStatus.denied] on the OS side. [hasRequestedBefore] is
/// tracked here, in the UI-facing layer, precisely because it is not an OS
/// concept, just a this-session UI-sequencing concern.
class LibraryPermissionState {
  const LibraryPermissionState({
    required this.status,
    required this.hasRequestedBefore,
  });

  final AppPermissionStatus status;
  final bool hasRequestedBefore;

  /// True only for the very first ask — the `permissions` spec's "First
  /// launch, permission not yet requested" scenario.
  bool get needsRationale =>
      status == AppPermissionStatus.denied && !hasRequestedBefore;
}

/// Drives the Library screen's permission gate.
///
/// Per the `permissions` spec's "Permission Check on Launch" requirement,
/// the check happens on Library screen entry (this provider's [build]),
/// never eagerly at app cold-start — nothing outside the Library feature
/// watches this provider.
@riverpod
class PermissionStatusNotifier extends _$PermissionStatusNotifier {
  bool _hasRequestedBefore = false;

  @override
  Future<LibraryPermissionState> build() async {
    final gateway = ref.watch(permissionGatewayProvider);
    final status = await gateway.checkAudioPermissionStatus();
    return LibraryPermissionState(
      status: status,
      hasRequestedBefore: _hasRequestedBefore,
    );
  }

  /// Invokes the OS permission dialog (or is a no-op on the OS side if
  /// permanently denied — callers MUST check [LibraryPermissionState.status]
  /// first and route to [PermissionGateway.openAppSettings] instead, per
  /// the "Permanently Denied Flow" requirement).
  Future<void> requestPermission() async {
    final gateway = ref.read(permissionGatewayProvider);
    state = const AsyncValue.loading();
    final status = await gateway.requestAudioPermission();
    _hasRequestedBefore = true;
    state = AsyncValue.data(
      LibraryPermissionState(status: status, hasRequestedBefore: true),
    );
  }

  /// Re-checks status WITHOUT invoking the OS dialog and WITHOUT resetting
  /// [_hasRequestedBefore] — called on `AppLifecycleState.resumed` by the
  /// Library page, per the "Permission Revoked After Grant" requirement.
  Future<void> refreshStatus() async {
    final gateway = ref.read(permissionGatewayProvider);
    final status = await gateway.checkAudioPermissionStatus();
    state = AsyncValue.data(
      LibraryPermissionState(
        status: status,
        hasRequestedBefore: _hasRequestedBefore,
      ),
    );
  }
}

/// Drives the `file_explorer` feature's storage-access gate.
///
/// Unlike [PermissionStatusNotifier], there is no `needsRationale`/
/// `hasRequestedBefore` distinction here: `MANAGE_EXTERNAL_STORAGE` is
/// granted through a dedicated Settings screen (not an OS dialog), so
/// there is only one gate state to show before it is granted.
@riverpod
class StoragePermissionStatusNotifier
    extends _$StoragePermissionStatusNotifier {
  @override
  Future<AppPermissionStatus> build() => ref
      .watch(permissionGatewayProvider)
      .checkManageExternalStoragePermissionStatus();

  Future<void> requestPermission() async {
    final gateway = ref.read(permissionGatewayProvider);
    state = const AsyncValue.loading();
    state = AsyncValue.data(
      await gateway.requestManageExternalStoragePermission(),
    );
  }
}
