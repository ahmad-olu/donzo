// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_item_parser_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(checklistItemParser)
final checklistItemParserProvider = ChecklistItemParserProvider._();

final class ChecklistItemParserProvider
    extends
        $FunctionalProvider<
          ChecklistItemParser,
          ChecklistItemParser,
          ChecklistItemParser
        >
    with $Provider<ChecklistItemParser> {
  ChecklistItemParserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checklistItemParserProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checklistItemParserHash();

  @$internal
  @override
  $ProviderElement<ChecklistItemParser> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChecklistItemParser create(Ref ref) {
    return checklistItemParser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChecklistItemParser value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChecklistItemParser>(value),
    );
  }
}

String _$checklistItemParserHash() =>
    r'0c95f7a0cf6fd258271caffba2f15e72a3b7374a';

@ProviderFor(resetPolicyScheduler)
final resetPolicySchedulerProvider = ResetPolicySchedulerProvider._();

final class ResetPolicySchedulerProvider
    extends
        $FunctionalProvider<
          ResetPolicyScheduler,
          ResetPolicyScheduler,
          ResetPolicyScheduler
        >
    with $Provider<ResetPolicyScheduler> {
  ResetPolicySchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'resetPolicySchedulerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$resetPolicySchedulerHash();

  @$internal
  @override
  $ProviderElement<ResetPolicyScheduler> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ResetPolicyScheduler create(Ref ref) {
    return resetPolicyScheduler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ResetPolicyScheduler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ResetPolicyScheduler>(value),
    );
  }
}

String _$resetPolicySchedulerHash() =>
    r'0c71fda070353f2b71fe71fd453b87d5b272e117';

@ProviderFor(checklistLocalDataSource)
final checklistLocalDataSourceProvider = ChecklistLocalDataSourceProvider._();

final class ChecklistLocalDataSourceProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChecklistLocalDataSource>,
          ChecklistLocalDataSource,
          FutureOr<ChecklistLocalDataSource>
        >
    with
        $FutureModifier<ChecklistLocalDataSource>,
        $FutureProvider<ChecklistLocalDataSource> {
  ChecklistLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checklistLocalDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checklistLocalDataSourceHash();

  @$internal
  @override
  $FutureProviderElement<ChecklistLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChecklistLocalDataSource> create(Ref ref) {
    return checklistLocalDataSource(ref);
  }
}

String _$checklistLocalDataSourceHash() =>
    r'e8756a04ce74bf4261b0528ad8fa908a8bd1af2b';

@ProviderFor(checklistRepository)
final checklistRepositoryProvider = ChecklistRepositoryProvider._();

final class ChecklistRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChecklistRepository>,
          ChecklistRepository,
          FutureOr<ChecklistRepository>
        >
    with
        $FutureModifier<ChecklistRepository>,
        $FutureProvider<ChecklistRepository> {
  ChecklistRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checklistRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checklistRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<ChecklistRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChecklistRepository> create(Ref ref) {
    return checklistRepository(ref);
  }
}

String _$checklistRepositoryHash() =>
    r'd8fb4ef798778935e2cab30a8b72affb8c5dca3f';
