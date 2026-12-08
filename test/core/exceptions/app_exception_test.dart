import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/core/exceptions/app_exception.dart';

void main() {
  group('AppException hierarchy', () {
    test('NetworkException has correct message', () {
      const e = NetworkException('No connection');
      expect(e.message, equals('No connection'));
      expect(e.toString(), contains('NetworkException'));
    });

    test('ServerException has message and optional statusCode', () {
      const e = ServerException('Not found', statusCode: 404);
      expect(e.message, equals('Not found'));
      expect(e.statusCode, equals(404));
    });

    test('ServerException statusCode is nullable', () {
      const e = ServerException('Error');
      expect(e.statusCode, isNull);
    });

    test('CacheException has correct message', () {
      // ignore: prefer_const_constructors — needed for runtime coverage
      final e = CacheException('Cache miss');
      expect(e.message, equals('Cache miss'));
      expect(e.toString(), contains('CacheException'));
    });

    test('UnknownException has correct message', () {
      const e = UnknownException('Unexpected error');
      expect(e.message, equals('Unexpected error'));
      expect(e.toString(), contains('UnknownException'));
    });

    test('All exceptions implement AppException', () {
      expect(const NetworkException('e'), isA<AppException>());
      expect(const ServerException('e'), isA<AppException>());
      expect(const CacheException('e'), isA<AppException>());
      expect(const UnknownException('e'), isA<AppException>());
    });

    test('All exceptions implement Exception', () {
      expect(const NetworkException('e'), isA<Exception>());
    });

    test('PermissionRequiredException has correct message and toString', () {
      const e = PermissionRequiredException('Audio permission not granted');
      expect(e.message, equals('Audio permission not granted'));
      expect(e.toString(), contains('PermissionRequiredException'));
      expect(e, isA<AppException>());
    });

    test('MediaStoreException has correct message and toString', () {
      const e = MediaStoreException('MediaStore query failed');
      expect(e.message, equals('MediaStore query failed'));
      expect(e.toString(), contains('MediaStoreException'));
      expect(e, isA<AppException>());
    });

    test('FileSystemAccessException has correct message and toString', () {
      const e = FileSystemAccessException('Directory listing failed');
      expect(e.message, equals('Directory listing failed'));
      expect(e.toString(), contains('FileSystemAccessException'));
      expect(e, isA<AppException>());
    });
  });
}
