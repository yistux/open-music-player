import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/features/playlists/data/datasources/app_database.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Fakes the platform channel `path_provider` normally talks to, so
/// `AppDatabase()`'s default constructor (and its private `_openConnection`
/// `LazyDatabase` callback) can be exercised without a real device/emulator.
class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.documentsPath);

  final String documentsPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => documentsPath;
}

void main() {
  late Directory tempDir;
  late PathProviderPlatform originalPlatform;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('app_database_test_');
    originalPlatform = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPlatform;
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('default constructor opens a real sqlite file under the app documents '
      'directory', () async {
    final db = AppDatabase();
    addTearDown(db.close);

    // Forces the LazyDatabase callback in `_openConnection` to actually
    // run (getApplicationDocumentsDirectory -> file path join ->
    // NativeDatabase.createInBackground) and the `beforeOpen` PRAGMA hook
    // to execute, instead of exercising only the lazy wrapper.
    final favorites = await db.select(db.favorites).get();
    expect(favorites, isEmpty);

    final dbFile = File('${tempDir.path}/open_music_player.sqlite');
    expect(dbFile.existsSync(), isTrue);
  });
}
