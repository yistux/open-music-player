import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../providers/library_providers.dart';

/// Main Library entry point: lists folders (grouped by parent directory
/// of each song's file path, see `LibraryRepository.getFolders`) instead
/// of a single flat list of every song on the device — per user feedback,
/// a flat all-songs list doesn't let them navigate the way they actually
/// organize music on-disk. Tapping a folder pushes `FolderDetailPage`.
class FolderListView extends ConsumerWidget {
  const FolderListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersProvider);

    return foldersAsync.when(
      data: (folders) {
        if (folders.isEmpty) {
          return const Center(child: Text('No folders found on this device.'));
        }
        return ListView.builder(
          itemCount: folders.length,
          itemBuilder: (context, index) {
            final folder = folders[index];
            return ListTile(
              leading: const Icon(Icons.folder),
              title: Text(
                folder.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text('${folder.songs.length} songs'),
              onTap: () => context.push(
                '/library/folders/${Uri.encodeComponent(folder.path)}',
              ),
            );
          },
        );
      },
      loading: () => const AppLoadingWidget(),
      error: (error, stackTrace) => AppErrorWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(foldersProvider),
      ),
    );
  }
}
