// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `/` is the Library screen itself — per design.md's Sequence Diagram
/// ("Cold start --> Library screen entry"), there is no separate home
/// shell between app launch and the Library's own permission gate.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// `/` is the Library screen itself — per design.md's Sequence Diagram
/// ("Cold start --> Library screen entry"), there is no separate home
/// shell between app launch and the Library's own permission gate.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// `/` is the Library screen itself — per design.md's Sequence Diagram
  /// ("Cold start --> Library screen entry"), there is no separate home
  /// shell between app launch and the Library's own permission gate.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'f9b845467391aad7dde501d9c9a7ae8ad20dfd1c';
