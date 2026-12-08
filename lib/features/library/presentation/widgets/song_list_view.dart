import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../providers/library_providers.dart';
import 'song_tile_list.dart';

/// Renders the scanned library. Tile rendering and the play-tap flow
/// (task 3.3: tap a song -> load the full list as the queue -> lazily
/// request `POST_NOTIFICATIONS` -> play -> navigate to the Player page)
/// live in [SongTileList], shared with `FolderDetailPage`'s folder-scoped
/// song list.
class SongListView extends ConsumerWidget {
  const SongListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsync = ref.watch(songsProvider);

    return songsAsync.when(
      data: (songs) {
        if (songs.isEmpty) {
          return const Center(child: Text('No songs found on this device.'));
        }
        return SongTileList(songs: songs);
      },
      loading: () => const AppLoadingWidget(),
      error: (error, stackTrace) => AppErrorWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(songsProvider),
      ),
    );
  }
}
