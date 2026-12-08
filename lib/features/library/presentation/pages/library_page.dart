import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/permissions/domain/entities/app_permission_status.dart';
import '../../../../core/permissions/presentation/providers/permission_providers.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../widgets/folder_list_view.dart';
import '../widgets/permission_gate_views.dart';

/// App home / Library entry point.
///
/// `ConsumerStatefulWidget` (not `ConsumerWidget`) specifically to host a
/// `WidgetsBindingObserver` — per the `permissions` spec's "Permission
/// Revoked After Grant" requirement, status MUST be re-checked on
/// `AppLifecycleState.resumed`, which has no equivalent in a stateless
/// `ConsumerWidget`.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(permissionStatusProvider.notifier).refreshStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissionAsync = ref.watch(permissionStatusProvider);
    final permissionGranted =
        permissionAsync.value?.status == AppPermissionStatus.granted;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        leading: IconButton(
          icon: const Icon(Icons.playlist_play),
          tooltip: 'Playlists',
          // Gated on the permission actually being granted: `favoriteSongsProvider`
          // (watched by the Playlists page's Favorites section) awaits
          // `songsProvider.future`, which throws `PermissionRequiredException`
          // without it — and per `songsProvider`'s own doc comment, this page
          // is the only call site expected to reach it pre-granted. Riverpod 3
          // retries that exception for ~38s (not an `Error`, so
          // `defaultRetry` doesn't short-circuit) before finally surfacing a
          // raw error, which read as an indefinite loading spinner in manual
          // testing. Blocking navigation here is simpler than teaching every
          // Playlists-side consumer of `songsProvider` to special-case this.
          onPressed: permissionGranted
              ? () => context.push('/playlists')
              : null,
        ),
      ),
      body: permissionAsync.when(
        data: (permissionState) => switch (permissionState.status) {
          AppPermissionStatus.granted => const FolderListView(),
          AppPermissionStatus.permanentlyDenied => PermissionSettingsView(
            onOpenSettings: () =>
                ref.read(permissionGatewayProvider).openAppSettings(),
          ),
          AppPermissionStatus.denied =>
            permissionState.needsRationale
                ? PermissionRationaleView(
                    onGrant: () => ref
                        .read(permissionStatusProvider.notifier)
                        .requestPermission(),
                  )
                : PermissionDeniedRetryView(
                    onRetry: () => ref
                        .read(permissionStatusProvider.notifier)
                        .requestPermission(),
                  ),
        },
        loading: () => const AppLoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(permissionStatusProvider),
        ),
      ),
    );
  }
}
