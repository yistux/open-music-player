import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../../../library/domain/entities/song.dart';
import '../../../player/presentation/providers/player_providers.dart';
import '../providers/playlists_providers.dart';

/// Favorites + user-created playlists.
///
/// **Phase 3's scope deviation note (superseded 2026-11-28 by task 4.8):**
/// this page originally only wired playlist-container CRUD
/// (create/delete); song-membership management (add/remove/reorder a song
/// within a playlist) was explicitly flagged out of scope pending a
/// follow-up change. Task 4.8 is that follow-up: tapping a playlist now
/// navigates to `PlaylistDetailPage` (`/playlists/:id`), which owns
/// remove/reorder; "add to playlist" lives in `SongListView` instead
/// (closer to where a user already has a song in hand).
class PlaylistsPage extends ConsumerWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists'),
        actions: [
          PopupMenuButton<void>(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () => context.push('/explorer'),
                child: const Text('File explorer'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        children: const [_FavoritesSection(), Divider(), _PlaylistsSection()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreatePlaylistDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showCreatePlaylistDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name != null && name.trim().isNotEmpty) {
      await ref.read(createPlaylistUseCaseProvider)(name.trim());
    }
  }
}

class _FavoritesSection extends ConsumerWidget {
  const _FavoritesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteSongsProvider);
    final currentSongId = ref.watch(playerStateProvider).value?.currentSong?.id;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Favorites',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        favoritesAsync.when(
          data: (songs) => songs.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('No favorites yet.'),
                )
              : Column(
                  children: songs.map((song) {
                    final isCurrent = song.id == currentSongId;
                    return ListTile(
                      selected: isCurrent,
                      selectedTileColor: theme.colorScheme.primaryContainer
                          .withValues(alpha: 0.3),
                      leading: IconButton(
                        icon: Icon(
                          isCurrent ? Icons.graphic_eq : Icons.favorite,
                        ),
                        onPressed: () =>
                            ref.read(toggleFavoriteUseCaseProvider)(song.id),
                      ),
                      title: Text(song.title),
                      subtitle: Text(song.artist),
                      onTap: () => _playFrom(
                        ref,
                        context,
                        songs,
                        song,
                        isCurrent: isCurrent,
                      ),
                    );
                  }).toList(),
                ),
          loading: () => const AppLoadingWidget(),
          error: (error, stackTrace) =>
              AppErrorWidget(message: error.toString()),
        ),
      ],
    );
  }

  /// Tapping a favorite now plays it (queue = the favorites list itself),
  /// matching `SongTileList._playFrom`. The heart icon (leading) remains
  /// the only way to toggle favorite status — fixes the bug where tapping
  /// a row toggled it off and made it vanish instead of playing it.
  /// If the tapped song is already the one playing, just navigate back to
  /// the Now Playing screen instead of reloading the queue and restarting.
  Future<void> _playFrom(
    WidgetRef ref,
    BuildContext context,
    List<Song> queue,
    Song tapped, {
    required bool isCurrent,
  }) async {
    if (!isCurrent) {
      final initialIndex = queue.indexOf(tapped);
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

class _PlaylistsSection extends ConsumerWidget {
  const _PlaylistsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'My Playlists',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        playlistsAsync.when(
          data: (playlistList) => playlistList.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('No playlists yet.'),
                )
              : Column(
                  children: playlistList
                      .map(
                        (playlist) => ListTile(
                          leading: const Icon(Icons.queue_music),
                          title: Text(playlist.name),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => ref.read(
                              deletePlaylistUseCaseProvider,
                            )(playlist.id),
                          ),
                          onTap: () =>
                              context.push('/playlists/${playlist.id}'),
                        ),
                      )
                      .toList(),
                ),
          loading: () => const AppLoadingWidget(),
          error: (error, stackTrace) =>
              AppErrorWidget(message: error.toString()),
        ),
      ],
    );
  }
}
