import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../../domain/entities/library_folder.dart';
import '../providers/library_providers.dart';
import '../widgets/song_tile_list.dart';

/// Songs within a single folder, reached by tapping an entry in
/// `FolderListView`. [folderPath] is matched against `foldersProvider`'s
/// `LibraryFolder.path` rather than threaded through the route as a full
/// object — re-deriving from the already-cached provider keeps this page
/// consistent on rescans without needing its own separate fetch.
class FolderDetailPage extends ConsumerWidget {
  const FolderDetailPage({required this.folderPath, super.key});

  final String folderPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersProvider);
    final folder = _findFolder(foldersAsync.value);

    return Scaffold(
      appBar: AppBar(title: Text(folder?.name ?? 'Folder')),
      body: foldersAsync.when(
        data: (folders) {
          if (folder == null || folder.songs.isEmpty) {
            return const Center(child: Text('No songs in this folder.'));
          }
          return SongTileList(songs: folder.songs);
        },
        loading: () => const AppLoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(foldersProvider),
        ),
      ),
    );
  }

  LibraryFolder? _findFolder(List<LibraryFolder>? folders) {
    if (folders == null) return null;
    for (final folder in folders) {
      if (folder.path == folderPath) return folder;
    }
    return null;
  }
}
