import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/features/playlists/data/datasources/app_database.dart';
import 'package:open_music_player/features/playlists/data/datasources/drift_datasource.dart';

/// Task 4.4 (integration, in-memory drift DB) + the storage half of task
/// 4.3 (the 500-entry history cap eviction — the qualifying-threshold MATH
/// is pure and already covered against a mocked datasource in
/// `playlists_repository_impl_test.dart`; this file instead verifies the
/// datasource's own "evict oldest beyond cap" contract against a real,
/// if in-memory, drift schema).
void main() {
  late AppDatabase db;
  late DriftDataSource dataSource;

  setUpAll(() {
    // This file intentionally opens more than one independent in-memory
    // `AppDatabase` within a single test run (see the "schema intent
    // check" test, which opens a second instance to toggle
    // `PRAGMA foreign_keys` in isolation) — drift's dev-mode warning
    // about that is a false positive here since they never share a
    // `QueryExecutor`. Test-only setting; no production code touched.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    dataSource = DriftDataSource(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('schema / migration sanity', () {
    test(
      'a fresh in-memory database opens with schemaVersion 1 and empty tables',
      () async {
        expect(db.schemaVersion, 1);
        await expectLater(dataSource.watchFavoriteSongIds(), emits(isEmpty));
        await expectLater(dataSource.watchHistorySongIds(), emits(isEmpty));
      },
    );
  });

  group('favorites', () {
    test(
      'toggleFavorite inserts then removes on a second call (idempotent toggle)',
      () async {
        await dataSource.toggleFavorite(1);
        expect(await dataSource.watchFavoriteSongIds().first, {1});

        await dataSource.toggleFavorite(1);
        expect(await dataSource.watchFavoriteSongIds().first, isEmpty);
      },
    );
  });

  group('playlists + cascade delete (4.4)', () {
    test(
      // Was a CRITICAL bug (see git history / engram
      // sdd/local-library-playback/apply-phase4-progress): SQLite only
      // ENFORCES foreign-key actions (including cascades) when
      // `PRAGMA foreign_keys = ON` is active for the connection, and
      // `AppDatabase` never issued that pragma. Fixed via a
      // `MigrationStrategy.beforeOpen` hook in `app_database.dart`, which
      // runs for every connection including this file's
      // `AppDatabase.withExecutor` test constructor — this test now
      // asserts the originally-intended cascade behavior.
      'deleting a playlist cascade-deletes its playlist_songs rows',
      () async {
        final playlistId = await dataSource.createPlaylist('Road Trip');
        await dataSource.addSongToPlaylist(playlistId, 10);
        await dataSource.addSongToPlaylist(playlistId, 20);

        await dataSource.deletePlaylist(playlistId);

        expect(await dataSource.watchPlaylists().first, isEmpty);
        final remainingMembers = await (db.select(
          db.playlistSongs,
        )..where((tbl) => tbl.playlistId.equals(playlistId))).get();
        expect(remainingMembers, isEmpty);
      },
    );

    test('deleting a playlist "currently playing" only removes persisted data '
        '(no in-memory queue exists at the datasource level to assert on, '
        'per the playlists spec — this test documents that deletePlaylist '
        'has no other side effect beyond its own tables)', () async {
      final playlistId = await dataSource.createPlaylist('Now Playing');
      await dataSource.addSongToPlaylist(playlistId, 99);

      await dataSource.deletePlaylist(playlistId);

      expect(await dataSource.watchPlaylists().first, isEmpty);
    });

    test(
      'addSongToPlaylist appends in order (position is preserved)',
      () async {
        final playlistId = await dataSource.createPlaylist('Ordered');
        await dataSource.addSongToPlaylist(playlistId, 1);
        await dataSource.addSongToPlaylist(playlistId, 2);
        await dataSource.addSongToPlaylist(playlistId, 3);

        expect(await dataSource.watchPlaylistSongIds(playlistId).first, [
          1,
          2,
          3,
        ]);
      },
    );

    test('removeSongFromPlaylist removes only the targeted song', () async {
      final playlistId = await dataSource.createPlaylist('Ordered');
      await dataSource.addSongToPlaylist(playlistId, 1);
      await dataSource.addSongToPlaylist(playlistId, 2);

      await dataSource.removeSongFromPlaylist(playlistId, 1);

      expect(await dataSource.watchPlaylistSongIds(playlistId).first, [2]);
    });

    test(
      'reorderPlaylistSong moves a song to the requested position',
      () async {
        final playlistId = await dataSource.createPlaylist('Ordered');
        await dataSource.addSongToPlaylist(playlistId, 1);
        await dataSource.addSongToPlaylist(playlistId, 2);
        await dataSource.addSongToPlaylist(playlistId, 3);

        // Move song 3 (last) to the front.
        await dataSource.reorderPlaylistSong(playlistId, 3, 0);

        expect(await dataSource.watchPlaylistSongIds(playlistId).first, [
          3,
          1,
          2,
        ]);
      },
    );
  });

  group('recordHistoryEntry — 500-entry cap eviction (4.3, storage half)', () {
    test(
      'inserting the 501st entry evicts exactly the single oldest row',
      () async {
        // Seed exactly 500 rows with strictly increasing, deterministic
        // `playedAt` timestamps far in the past, so there is no ambiguity
        // about which row is "oldest" and no flakiness from the real
        // `recordHistoryEntry` call's own `currentDateAndTime` default
        // being compared against another `currentDateAndTime` default.
        final seedBase = DateTime.utc(2020); // Jan 1st (default month/day)
        await db.batch((batch) {
          batch.insertAll(db.history, [
            for (var i = 0; i < 500; i++)
              HistoryCompanion.insert(
                // `watchHistorySongIds` does `int.parse(row.songId)` (the
                // column is stored as text but always holds a stringified
                // MediaStore song id) — seed with numeric strings, not an
                // arbitrary "seed-N" label, or that parse would throw.
                songId: '$i',
                playedAt: Value(seedBase.add(Duration(minutes: i))),
              ),
          ]);
        });

        final before = await dataSource.watchHistorySongIds().first;
        expect(before, hasLength(500));
        // Most-recently-played first -> seed-499 (the latest seeded
        // timestamp) must be at the front.
        expect(before.first, 499);

        // This call's `playedAt` defaults to `currentDateAndTime`, which
        // is 2026-ish "now" — guaranteed later than every 2020 seed row.
        await dataSource.recordHistoryEntry(12345);

        final after = await dataSource.watchHistorySongIds().first;
        expect(after, hasLength(500));
        // The newly-recorded song is now the most recent.
        expect(after.first, 12345);
        // The single oldest seeded row (seed-0 -> songId 0) was evicted.
        expect(after.contains(0), isFalse);
        // The second-oldest seeded row (seed-1 -> songId 1) survived —
        // confirms exactly one row was evicted, not more.
        expect(after.contains(1), isTrue);
      },
    );

    test('inserting while under the cap does not evict anything', () async {
      await dataSource.recordHistoryEntry(1);
      await dataSource.recordHistoryEntry(2);
      await dataSource.recordHistoryEntry(3);

      final ids = await dataSource.watchHistorySongIds().first;
      expect(ids, hasLength(3));
      expect(ids, containsAll([1, 2, 3]));
    });
  });
}
