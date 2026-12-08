import 'package:on_audio_query/on_audio_query.dart';

import '../../../../core/exceptions/app_exception.dart';
import '../../domain/entities/song.dart';

/// Isolates `on_audio_query` to this single file, per ADR-001 — the package
/// is archived upstream; if it ever needs to be forked, only this file
/// (and its mapping extension below) should require changes.
///
/// Exposes a single [getSongs] method: [Album]/[Artist]/[LibraryFolder]
/// aggregation is derived from the song list in
/// `LibraryRepositoryImpl`, not queried separately — there is no native
/// folder-query API, and deriving everything from one list keeps the
/// grouping logic engine-agnostic and independently testable.
abstract interface class MediaStoreDataSource {
  /// Queries every song visible to MediaStore.
  ///
  /// Throws [MediaStoreException] if the underlying query fails. Does NOT
  /// check permission status itself — callers (the repository) are
  /// responsible for permission gating, per the `library` spec.
  Future<List<Song>> getSongs();
}

class OnAudioQueryDataSource implements MediaStoreDataSource {
  OnAudioQueryDataSource(this._query);

  /// Production entry point — constructs its own `on_audio_query` client
  /// internally so callers (the `@riverpod` provider) never need to import
  /// `on_audio_query` themselves. Keeps the single-file isolation promised
  /// above real for library_providers.dart, not just in theory.
  OnAudioQueryDataSource.live() : this(OnAudioQuery());

  final OnAudioQuery _query;

  @override
  Future<List<Song>> getSongs() async {
    try {
      final songs = await _query.querySongs();
      return songs.map((song) => song.toEntity()).toList();
    } catch (e) {
      throw MediaStoreException('Failed to query songs from MediaStore: $e');
    }
  }
}

extension on SongModel {
  /// Maps `on_audio_query`'s [SongModel] to the domain [Song] entity.
  ///
  /// Falls back to `'Unknown Artist'` for a missing/null artist tag, per
  /// the `library` spec's Album/Artist Aggregation requirement — applied
  /// here at the mapping boundary so every downstream consumer (including
  /// album/artist derivation) sees a non-null, deterministic artist name.
  ///
  /// Falls back to the conventional MediaStore content URI
  /// (`content://media/external/audio/media/<id>`) when [SongModel.uri]
  /// is null, which can happen depending on platform/query flags.
  Song toEntity() {
    return Song(
      id: id,
      title: title,
      artist: artist?.trim().isNotEmpty == true ? artist! : 'Unknown Artist',
      album: album,
      albumId: albumId,
      duration: duration != null
          ? Duration(milliseconds: duration!)
          : Duration.zero,
      uri: uri ?? 'content://media/external/audio/media/$id',
      filePath: data,
    );
  }
}
