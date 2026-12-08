import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';

class MockPermissionGateway extends Mock implements PermissionGateway {}

void main() {
  late MockPermissionGateway gateway;
  late ProviderContainer container;

  setUp(() {
    gateway = MockPermissionGateway();
    container = ProviderContainer(
      overrides: [permissionGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);
  });

  group('build (initial check)', () {
    test('reports granted without hasRequestedBefore', () async {
      when(
        () => gateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);

      final state = await container.read(permissionStatusProvider.future);

      expect(state.status, AppPermissionStatus.granted);
      expect(state.hasRequestedBefore, isFalse);
      expect(state.needsRationale, isFalse);
    });

    test(
      'reports denied + needsRationale true on first-ever check (not yet requested)',
      () async {
        when(
          () => gateway.checkAudioPermissionStatus(),
        ).thenAnswer((_) async => AppPermissionStatus.denied);

        final state = await container.read(permissionStatusProvider.future);

        expect(state.status, AppPermissionStatus.denied);
        expect(state.hasRequestedBefore, isFalse);
        expect(state.needsRationale, isTrue);
      },
    );

    test('reports permanentlyDenied', () async {
      when(
        () => gateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.permanentlyDenied);

      final state = await container.read(permissionStatusProvider.future);

      expect(state.status, AppPermissionStatus.permanentlyDenied);
      expect(state.needsRationale, isFalse);
    });
  });

  group('requestPermission', () {
    test(
      'invokes the OS dialog and marks hasRequestedBefore, needsRationale false even if denied again',
      () async {
        when(
          () => gateway.checkAudioPermissionStatus(),
        ).thenAnswer((_) async => AppPermissionStatus.denied);
        when(
          () => gateway.requestAudioPermission(),
        ).thenAnswer((_) async => AppPermissionStatus.denied);

        final notifier = container.read(permissionStatusProvider.notifier);
        await container.read(permissionStatusProvider.future);

        await notifier.requestPermission();

        final state = container.read(permissionStatusProvider).value!;
        expect(state.status, AppPermissionStatus.denied);
        expect(state.hasRequestedBefore, isTrue);
        // Having been asked once already, a second denial must NOT trigger
        // the first-launch rationale again.
        expect(state.needsRationale, isFalse);
        verify(() => gateway.requestAudioPermission()).called(1);
      },
    );

    test('granted after requesting updates state to granted', () async {
      when(
        () => gateway.checkAudioPermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.denied);
      when(
        () => gateway.requestAudioPermission(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);

      final notifier = container.read(permissionStatusProvider.notifier);
      await container.read(permissionStatusProvider.future);

      await notifier.requestPermission();

      final state = container.read(permissionStatusProvider).value!;
      expect(state.status, AppPermissionStatus.granted);
    });
  });

  group('refreshStatus — revoked mid-session', () {
    test(
      'granted initially, then revoked via settings -> refreshStatus reflects denied without calling the OS dialog',
      () async {
        when(
          () => gateway.checkAudioPermissionStatus(),
        ).thenAnswer((_) async => AppPermissionStatus.granted);

        final notifier = container.read(permissionStatusProvider.notifier);
        final initial = await container.read(permissionStatusProvider.future);
        expect(initial.status, AppPermissionStatus.granted);

        // Simulate the permission being revoked from system settings while
        // the app was backgrounded.
        when(
          () => gateway.checkAudioPermissionStatus(),
        ).thenAnswer((_) async => AppPermissionStatus.denied);

        await notifier.refreshStatus();

        final state = container.read(permissionStatusProvider).value!;
        expect(state.status, AppPermissionStatus.denied);
        verifyNever(() => gateway.requestAudioPermission());
      },
    );

    test(
      'refreshStatus preserves hasRequestedBefore (does not reset the rationale flag)',
      () async {
        when(
          () => gateway.checkAudioPermissionStatus(),
        ).thenAnswer((_) async => AppPermissionStatus.denied);
        when(
          () => gateway.requestAudioPermission(),
        ).thenAnswer((_) async => AppPermissionStatus.denied);

        final notifier = container.read(permissionStatusProvider.notifier);
        await container.read(permissionStatusProvider.future);
        await notifier.requestPermission();

        await notifier.refreshStatus();

        final state = container.read(permissionStatusProvider).value!;
        expect(state.hasRequestedBefore, isTrue);
        expect(state.needsRationale, isFalse);
      },
    );
  });

  group('StoragePermissionStatusNotifier', () {
    test('build reports the gateway checked status', () async {
      when(
        () => gateway.checkManageExternalStoragePermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.denied);

      final status = await container.read(
        storagePermissionStatusProvider.future,
      );

      expect(status, AppPermissionStatus.denied);
    });

    test('requestPermission invokes the gateway and updates state', () async {
      when(
        () => gateway.checkManageExternalStoragePermissionStatus(),
      ).thenAnswer((_) async => AppPermissionStatus.denied);
      when(
        () => gateway.requestManageExternalStoragePermission(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);

      final notifier = container.read(storagePermissionStatusProvider.notifier);
      await container.read(storagePermissionStatusProvider.future);

      await notifier.requestPermission();

      final status = container.read(storagePermissionStatusProvider).value;
      expect(status, AppPermissionStatus.granted);
      verify(() => gateway.requestManageExternalStoragePermission()).called(1);
    });
  });
}
