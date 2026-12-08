sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException(super.message);
}

final class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});
  final int? statusCode;
}

final class CacheException extends AppException {
  const CacheException(super.message);
}

final class UnknownException extends AppException {
  const UnknownException(super.message);
}

/// Thrown when a gated action (e.g. a `library` scan) is attempted before
/// the required runtime permission has been granted, or after it was
/// revoked mid-session. Distinct from [CacheException]/[UnknownException]
/// so callers can route to a permission-request UI state instead of a
/// generic retry-capable error state (see `permissions`/`library` specs,
/// change `local-library-playback`).
final class PermissionRequiredException extends AppException {
  const PermissionRequiredException(super.message);
}

/// Thrown when the underlying MediaStore query (`on_audio_query`, ADR-001)
/// fails — e.g. the content provider is unavailable. Kept distinct from
/// [UnknownException] per the `library` spec's "Scan Failure Handling"
/// requirement: MediaStore failures MUST surface as their own error state,
/// never as a silent empty list.
final class MediaStoreException extends AppException {
  const MediaStoreException(super.message);
}

/// Thrown when `dart:io` fails to list a directory in the `file_explorer`
/// fallback feature — e.g. permission denied at the OS level or a path
/// that no longer exists. Kept distinct from [MediaStoreException]: this
/// is a real-filesystem failure, not a MediaStore query failure, even
/// though both surface through the same `AppErrorWidget` retry UI.
final class FileSystemAccessException extends AppException {
  const FileSystemAccessException(super.message);
}
