import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../../domain/entities/playlist.dart' as entities;
import '../providers/playlists_providers.dart';

/// Task 4.8 (folds in Phase 3's descoped playlist song-membership UI):
/// lists a playlist's songs in position order with remove/reorder
/// controls.
///
/// **DEVIATION (documented, not silent):** reorder is exposed via
/// up/down `IconButton`s per row, not a drag-and-drop
/// `ReorderableListView`. The task text says "remove/reorder controls"
/// without mandating drag UX; up/down buttons call the exact same
/// `reorderPlaylistSongUseCase` and are both simpler to implement
/// correctly (no manual index-shifting math to get the drag-insert
/// semantics right) and far more reliably testable with `flutter_test`
/// (button taps vs. simulating drag gestures) — a reasonable, explicitly
/// flagged scope/UX trade-off.
class PlaylistDetailPage extends ConsumerWidget {
  const PlaylistDetailPage({required this.playlistId, super.key});

  final int playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsync = ref.watch(playlistSongsProvider(playlistId));
    final playlistsAsync = ref.watch(playlistsProvider);
    final name = playlistsAsync.value
        ?.firstWhereOrNull((playlist) => playlist.id == playlistId)
        ?.name;

    return Scaffold(
      appBar: AppBar(title: Text(name ?? 'Playlist')),
      body: songsAsync.when(
        data: (songs) {
          if (songs.isEmpty) {
            return const Center(child: Text('This playlist has no songs yet.'));
          }
          return ListView.builder(
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return ListTile(
                key: ValueKey('playlist-song-${song.id}'),
                leading: const Icon(Icons.music_note),
                title: Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  song.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_upward),
                      tooltip: 'Move up',
                      onPressed: index == 0
                          ? null
                          : () => ref.read(reorderPlaylistSongUseCaseProvider)(
                              playlistId,
                              song.id,
                              index - 1,
                            ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_downward),
                      tooltip: 'Move down',
                      onPressed: index == songs.length - 1
                          ? null
                          : () => ref.read(reorderPlaylistSongUseCaseProvider)(
                              playlistId,
                              song.id,
                              index + 1,
                            ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      tooltip: 'Remove from playlist',
                      onPressed: () => ref.read(
                        removeSongFromPlaylistUseCaseProvider,
                      )(playlistId, song.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const AppLoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(playlistSongsProvider(playlistId)),
        ),
      ),
    );
  }
}

extension on List<entities.Playlist> {
  entities.Playlist? firstWhereOrNull(bool Function(entities.Playlist) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
