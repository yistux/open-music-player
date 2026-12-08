import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/file_explorer/presentation/pages/file_explorer_page.dart';
import '../../features/library/presentation/pages/folder_detail_page.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/player/presentation/pages/player_page.dart';
import '../../features/playlists/presentation/pages/playlist_detail_page.dart';
import '../../features/playlists/presentation/pages/playlists_page.dart';

part 'app_router.g.dart';

/// `/` is the Library screen itself — per design.md's Sequence Diagram
/// ("Cold start --> Library screen entry"), there is no separate home
/// shell between app launch and the Library's own permission gate.
@riverpod
GoRouter appRouter(Ref ref) => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LibraryPage()),
    // Folder-based library browsing: tapping a folder in `FolderListView`
    // pushes here with the folder's path URL-encoded in the segment.
    // go_router already URL-decodes path params internally, so no manual
    // `Uri.decodeComponent` here — doing it twice throws
    // "Illegal percent encoding in URI" for any real folder name
    // containing a literal `%` (e.g. "100% Chill").
    GoRoute(
      path: '/library/folders/:path',
      builder: (context, state) =>
          FolderDetailPage(folderPath: state.pathParameters['path']!),
    ),
    GoRoute(path: '/player', builder: (context, state) => const PlayerPage()),
    GoRoute(
      path: '/playlists',
      builder: (context, state) => const PlaylistsPage(),
    ),
    // Task 4.8: playlist-detail view (song-membership remove/reorder).
    GoRoute(
      path: '/playlists/:id',
      builder: (context, state) => PlaylistDetailPage(
        playlistId: int.parse(state.pathParameters['id']!),
      ),
    ),
    // `file_explorer` fallback feature. A query param (not a path param)
    // is used so arbitrary directory depth is supported without a fixed
    // set of routes — `Uri(queryParameters: ...)` handles the encoding,
    // `state.uri.queryParameters` the decoding, so no manual
    // encode/decode call here.
    GoRoute(
      path: '/explorer',
      builder: (context, state) =>
          FileExplorerPage(path: state.uri.queryParameters['path']),
    ),
  ],
);
