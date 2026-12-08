import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../player/presentation/providers/player_providers.dart';
import '../../../playlists/domain/entities/playlist.dart';
import '../../../playlists/presentation/providers/playlists_providers.dart';
import '../../domain/entities/song.dart';

/// Shared tile-rendering + tap-to-play/favorite/add-to-playlist logic for
/// any already-resolved [songs] list, extracted out of `SongListView` so
/// `FolderDetailPage` can reuse it for a folder-scoped subset without
/// duplicating the tile/dialog/queue-loading code.
class SongTileList extends ConsumerWidget {
  const SongTileList({required this.songs, super.key});

  final List<Song> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoritesProvider).value ?? const <int>{};
    final currentSongId = ref.watch(playerStateProvider).value?.currentSong?.id;
    final theme = Theme.of(context);

    return ListView.builder(
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        final isFavorite = favoriteIds.contains(song.id);
        final isCurrent = song.id == currentSongId;
        return ListTile(
          selected: isCurrent,
          selectedTileColor: theme.colorScheme.primaryContainer.withValues(
            alpha: 0.3,
          ),
          leading: Icon(isCurrent ? Icons.graphic_eq : Icons.music_note),
          title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${song.artist} • ${song.album ?? 'Unknown Album'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                onPressed: () =>
                    ref.read(toggleFavoriteUseCaseProvider)(song.id),
              ),
              IconButton(
                icon: const Icon(Icons.playlist_add),
                tooltip: 'Add to playlist',
                onPressed: () => _showAddToPlaylistDialog(ref, context, song),
              ),
            ],
          ),
          onTap: () =>
              _playFrom(ref, context, songs, index, isCurrent: isCurrent),
        );
      },
    );
  }

  Future<void> _showAddToPlaylistDialog(
    WidgetRef ref,
    BuildContext context,
    Song song,
  ) async {
    final playlists = await ref
        .read(playlistsProvider.future)
        .catchError((_) => const <Playlist>[]);
    if (!context.mounted) return;
    final selected = await showDialog<Playlist>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add to playlist'),
        content: playlists.isEmpty
            ? const Text(
                'No playlists yet — create one from the Playlists tab.',
              )
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    return ListTile(
                      leading: const Icon(Icons.queue_music),
                      title: Text(playlist.name),
                      onTap: () => Navigator.of(dialogContext).pop(playlist),
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selected != null) {
      await ref.read(addSongToPlaylistUseCaseProvider)(selected.id, song.id);
    }
  }

  Future<void> _playFrom(
    WidgetRef ref,
    BuildContext context,
    List<Song> queue,
    int initialIndex, {
    required bool isCurrent,
  }) async {
    // Tapping the already-playing song should just take the user back to
    // the Now Playing screen, not reload the queue and restart it from 0.
    if (!isCurrent) {
      await ref.read(loadQueueUseCaseProvider)(
        queue,
        initialIndex: initialIndex,
      );
      await ref.read(notificationPermissionProvider.notifier).ensureRequested();
      await ref.read(playUseCaseProvider)();
    }
    if (context.mounted) unawaited(context.push('/player'));
  }
}
