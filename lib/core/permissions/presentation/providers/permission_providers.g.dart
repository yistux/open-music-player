// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permission_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Singleton gateway instance — cheap, stateless, kept alive for the app's
/// lifetime so every feature shares one [PermissionGateway].

@ProviderFor(permissionGateway)
final permissionGatewayProvider = PermissionGatewayProvider._();

/// Singleton gateway instance — cheap, stateless, kept alive for the app's
/// lifetime so every feature shares one [PermissionGateway].

final class PermissionGatewayProvider
    extends
        $FunctionalProvider<
          PermissionGateway,
          PermissionGateway,
          PermissionGateway
        >
    with $Provider<PermissionGateway> {
  /// Singleton gateway instance — cheap, stateless, kept alive for the app's
  /// lifetime so every feature shares one [PermissionGateway].
  PermissionGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionGatewayHash();

  @$internal
  @override
  $ProviderElement<PermissionGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PermissionGateway create(Ref ref) {
    return permissionGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PermissionGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PermissionGateway>(value),
    );
  }
}

String _$permissionGatewayHash() => r'ec2e25117017b3623ec682f722db124667b7e7b2';

/// Drives the Library screen's permission gate.
///
/// Per the `permissions` spec's "Permission Check on Launch" requirement,
/// the check happens on Library screen entry (this provider's [build]),
/// never eagerly at app cold-start — nothing outside the Library feature
/// watches this provider.

@ProviderFor(PermissionStatusNotifier)
final permissionStatusProvider = PermissionStatusNotifierProvider._();

/// Drives the Library screen's permission gate.
///
/// Per the `permissions` spec's "Permission Check on Launch" requirement,
/// the check happens on Library screen entry (this provider's [build]),
/// never eagerly at app cold-start — nothing outside the Library feature
/// watches this provider.
final class PermissionStatusNotifierProvider
    extends
        $AsyncNotifierProvider<
          PermissionStatusNotifier,
          LibraryPermissionState
        > {
  /// Drives the Library screen's permission gate.
  ///
  /// Per the `permissions` spec's "Permission Check on Launch" requirement,
  /// the check happens on Library screen entry (this provider's [build]),
  /// never eagerly at app cold-start — nothing outside the Library feature
  /// watches this provider.
  PermissionStatusNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionStatusNotifierHash();

  @$internal
  @override
  PermissionStatusNotifier create() => PermissionStatusNotifier();
}

String _$permissionStatusNotifierHash() =>
    r'7bca2c7a40c1371cdd9e4e2fdec912163d17eab6';

/// Drives the Library screen's permission gate.
///
/// Per the `permissions` spec's "Permission Check on Launch" requirement,
/// the check happens on Library screen entry (this provider's [build]),
/// never eagerly at app cold-start — nothing outside the Library feature
/// watches this provider.

abstract class _$PermissionStatusNotifier
    extends $AsyncNotifier<LibraryPermissionState> {
  FutureOr<LibraryPermissionState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<LibraryPermissionState>, LibraryPermissionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<LibraryPermissionState>,
                LibraryPermissionState
              >,
              AsyncValue<LibraryPermissionState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Drives the `file_explorer` feature's storage-access gate.
///
/// Unlike [PermissionStatusNotifier], there is no `needsRationale`/
/// `hasRequestedBefore` distinction here: `MANAGE_EXTERNAL_STORAGE` is
/// granted through a dedicated Settings screen (not an OS dialog), so
/// there is only one gate state to show before it is granted.

@ProviderFor(StoragePermissionStatusNotifier)
final storagePermissionStatusProvider =
    StoragePermissionStatusNotifierProvider._();

/// Drives the `file_explorer` feature's storage-access gate.
///
/// Unlike [PermissionStatusNotifier], there is no `needsRationale`/
/// `hasRequestedBefore` distinction here: `MANAGE_EXTERNAL_STORAGE` is
/// granted through a dedicated Settings screen (not an OS dialog), so
/// there is only one gate state to show before it is granted.
final class StoragePermissionStatusNotifierProvider
    extends
        $AsyncNotifierProvider<
          StoragePermissionStatusNotifier,
          AppPermissionStatus
        > {
  /// Drives the `file_explorer` feature's storage-access gate.
  ///
  /// Unlike [PermissionStatusNotifier], there is no `needsRationale`/
  /// `hasRequestedBefore` distinction here: `MANAGE_EXTERNAL_STORAGE` is
  /// granted through a dedicated Settings screen (not an OS dialog), so
  /// there is only one gate state to show before it is granted.
  StoragePermissionStatusNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storagePermissionStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storagePermissionStatusNotifierHash();

  @$internal
  @override
  StoragePermissionStatusNotifier create() => StoragePermissionStatusNotifier();
}

String _$storagePermissionStatusNotifierHash() =>
    r'a797d2e9045c86df4abc00861102fa46d3e9bd1f';

/// Drives the `file_explorer` feature's storage-access gate.
///
/// Unlike [PermissionStatusNotifier], there is no `needsRationale`/
/// `hasRequestedBefore` distinction here: `MANAGE_EXTERNAL_STORAGE` is
/// granted through a dedicated Settings screen (not an OS dialog), so
/// there is only one gate state to show before it is granted.

abstract class _$StoragePermissionStatusNotifier
    extends $AsyncNotifier<AppPermissionStatus> {
  FutureOr<AppPermissionStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<AppPermissionStatus>, AppPermissionStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AppPermissionStatus>, AppPermissionStatus>,
              AsyncValue<AppPermissionStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
