import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../../../core/permissions/domain/entities/app_permission_status.dart';
import '../../../../core/permissions/presentation/providers/permission_providers.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../../../library/domain/entities/song.dart';
import '../../../player/presentation/providers/player_providers.dart';
import '../../domain/entities/file_explorer_entry.dart';
import '../providers/file_explorer_providers.dart';
import '../widgets/storage_access_gate_view.dart';

/// Real-filesystem fallback browser — reached via the Playlists page's
/// overflow menu. [path] is `null` at the root; child-folder navigation
/// pushes `/explorer?path=...` with the next path, per the plan's
/// query-param (not path-param) design, which supports arbitrary depth
/// without a fixed set of routes.
class FileExplorerPage extends ConsumerWidget {
  const FileExplorerPage({this.path, super.key});

  final String? path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storageStatusAsync = ref.watch(storagePermissionStatusProvider);
    final granted = storageStatusAsync.value == AppPermissionStatus.granted;

    if (!granted) {
      return Scaffold(
        appBar: AppBar(title: const Text('File explorer')),
        body: storageStatusAsync.isLoading
            ? const AppLoadingWidget()
            : StorageAccessGateView(
                onGrant: () => ref
                    .read(storagePermissionStatusProvider.notifier)
                    .requestPermission(),
              ),
      );
    }

    final repository = ref.watch(fileExplorerRepositoryProvider);
    final effectivePath = path ?? repository.rootPath;
    final entriesAsync = ref.watch(directoryEntriesProvider(effectivePath));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          effectivePath == repository.rootPath
              ? 'File explorer'
              : p.basename(effectivePath),
        ),
      ),
      body: entriesAsync.when(
        data: (entries) => entries.isEmpty
            ? const Center(child: Text('This folder is empty.'))
            : ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return ListTile(
                    leading: Icon(
                      entry.isDirectory ? Icons.folder : Icons.music_note,
                    ),
                    title: Text(entry.name),
                    onTap: () => entry.isDirectory
                        ? context.push(_childUri(entry.path))
                        : _playAdHoc(ref, context, entry),
                  );
                },
              ),
        loading: () => const AppLoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(directoryEntriesProvider(effectivePath)),
        ),
      ),
    );
  }

  String _childUri(String childPath) =>
      Uri(path: '/explorer', queryParameters: {'path': childPath}).toString();

  /// Plays [entry] as a one-off, outside the normal queue — it has no
  /// MediaStore id, so it cannot be favorited or added to a playlist.
  /// Deliberately skips the "already playing -> don't restart"
  /// optimization that `SongTileList`/`Favorites` have: this is a
  /// fallback screen, not worth the added complexity.
  Future<void> _playAdHoc(
    WidgetRef ref,
    BuildContext context,
    FileExplorerEntry entry,
  ) async {
    final song = Song(
      id: -1,
      title: p.basenameWithoutExtension(entry.path),
      artist: 'Unknown Artist',
      album: null,
      albumId: null,
      duration: Duration.zero,
      uri: Uri.file(entry.path).toString(),
      filePath: entry.path,
    );

    await ref.read(loadQueueUseCaseProvider)([song]);
    await ref.read(notificationPermissionProvider.notifier).ensureRequested();
    await ref.read(playUseCaseProvider)();
    if (context.mounted) unawaited(context.push('/player'));
  }
}
