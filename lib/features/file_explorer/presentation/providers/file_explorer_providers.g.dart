// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_explorer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Stateless and cheap — kept alive like `libraryRepositoryProvider`, for
/// the same reason (a single shared instance for the app's lifetime).

@ProviderFor(fileExplorerRepository)
final fileExplorerRepositoryProvider = FileExplorerRepositoryProvider._();

/// Stateless and cheap — kept alive like `libraryRepositoryProvider`, for
/// the same reason (a single shared instance for the app's lifetime).

final class FileExplorerRepositoryProvider
    extends
        $FunctionalProvider<
          FileExplorerRepository,
          FileExplorerRepository,
          FileExplorerRepository
        >
    with $Provider<FileExplorerRepository> {
  /// Stateless and cheap — kept alive like `libraryRepositoryProvider`, for
  /// the same reason (a single shared instance for the app's lifetime).
  FileExplorerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileExplorerRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileExplorerRepositoryHash();

  @$internal
  @override
  $ProviderElement<FileExplorerRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FileExplorerRepository create(Ref ref) {
    return fileExplorerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileExplorerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileExplorerRepository>(value),
    );
  }
}

String _$fileExplorerRepositoryHash() =>
    r'8de786641b923b64a1ecf63a1669058a9b6dd2f1';

@ProviderFor(listDirectoryUseCase)
final listDirectoryUseCaseProvider = ListDirectoryUseCaseProvider._();

final class ListDirectoryUseCaseProvider
    extends
        $FunctionalProvider<
          ListDirectoryUseCase,
          ListDirectoryUseCase,
          ListDirectoryUseCase
        >
    with $Provider<ListDirectoryUseCase> {
  ListDirectoryUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'listDirectoryUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$listDirectoryUseCaseHash();

  @$internal
  @override
  $ProviderElement<ListDirectoryUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ListDirectoryUseCase create(Ref ref) {
    return listDirectoryUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ListDirectoryUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ListDirectoryUseCase>(value),
    );
  }
}

String _$listDirectoryUseCaseHash() =>
    r'70d63263561c7add64e784944fa01b3ed84011e1';

@ProviderFor(directoryEntries)
final directoryEntriesProvider = DirectoryEntriesFamily._();

final class DirectoryEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FileExplorerEntry>>,
          List<FileExplorerEntry>,
          FutureOr<List<FileExplorerEntry>>
        >
    with
        $FutureModifier<List<FileExplorerEntry>>,
        $FutureProvider<List<FileExplorerEntry>> {
  DirectoryEntriesProvider._({
    required DirectoryEntriesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'directoryEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$directoryEntriesHash();

  @override
  String toString() {
    return r'directoryEntriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<FileExplorerEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FileExplorerEntry>> create(Ref ref) {
    final argument = this.argument as String;
    return directoryEntries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DirectoryEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$directoryEntriesHash() => r'7452367cb83086fd643b2b301097ebd9687ec85c';

final class DirectoryEntriesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<FileExplorerEntry>>, String> {
  DirectoryEntriesFamily._()
    : super(
        retry: null,
        name: r'directoryEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DirectoryEntriesProvider call(String path) =>
      DirectoryEntriesProvider._(argument: path, from: this);

  @override
  String toString() => r'directoryEntriesProvider';
}
