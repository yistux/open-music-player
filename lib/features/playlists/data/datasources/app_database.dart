import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// `favorites`: one row per favorited song, keyed by the stable MediaStore
/// song id (per playlists spec's "Data Isolation from MediaStore"
/// requirement — re-scanning the library must not lose/duplicate this).
class Favorites extends Table {
  TextColumn get songId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {songId};
}

/// `playlists`: user-created containers.
class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// `playlist_songs`: many-to-many with an explicit ordering column.
/// `ON DELETE CASCADE` on `playlistId` satisfies the "delete playlist
/// currently playing" scenario — the in-memory queue is a `List<Song>`
/// snapshot at load time, unaffected by this cascade.
class PlaylistSongs extends Table {
  IntColumn get playlistId =>
      integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get songId => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {playlistId, songId};
}

/// `history`: append-only, capped at 500 rows (evict-oldest on insert over
/// cap, per the confirmed playlists spec default). Threshold for recording
/// an entry (>=50% duration or >=30s, whichever is less) is enforced by the
/// `playlists` repository/use case — not by this schema.
class History extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get songId => text()();
  DateTimeColumn get playedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Favorites, Playlists, PlaylistSongs, History])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test-only constructor — accepts an in-memory/custom [QueryExecutor]
  /// (e.g. drift's `NativeDatabase.memory()`) per the design's Testing
  /// Strategy (integration tests against an in-memory DB).
  AppDatabase.withExecutor(super.executor);

  @override
  int get schemaVersion => 1;

  /// SQLite does not enforce `ON DELETE CASCADE` (declared on
  /// [PlaylistSongs.playlistId]) unless foreign keys are explicitly turned
  /// on per-connection — `beforeOpen` runs for every connection (including
  /// `AppDatabase.withExecutor`'s test executors), so this applies
  /// consistently in both production and tests.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'open_music_player.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
