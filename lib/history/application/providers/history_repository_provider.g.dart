// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(historyLocalDataSource)
final historyLocalDataSourceProvider = HistoryLocalDataSourceProvider._();

final class HistoryLocalDataSourceProvider
    extends
        $FunctionalProvider<
          AsyncValue<HistoryLocalDataSource>,
          HistoryLocalDataSource,
          FutureOr<HistoryLocalDataSource>
        >
    with
        $FutureModifier<HistoryLocalDataSource>,
        $FutureProvider<HistoryLocalDataSource> {
  HistoryLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyLocalDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyLocalDataSourceHash();

  @$internal
  @override
  $FutureProviderElement<HistoryLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HistoryLocalDataSource> create(Ref ref) {
    return historyLocalDataSource(ref);
  }
}

String _$historyLocalDataSourceHash() =>
    r'1f5159a904e7761e3046041c90b697c3ae639b2b';

@ProviderFor(historyRepository)
final historyRepositoryProvider = HistoryRepositoryProvider._();

final class HistoryRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<HistoryRepository>,
          HistoryRepository,
          FutureOr<HistoryRepository>
        >
    with
        $FutureModifier<HistoryRepository>,
        $FutureProvider<HistoryRepository> {
  HistoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<HistoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HistoryRepository> create(Ref ref) {
    return historyRepository(ref);
  }
}

String _$historyRepositoryHash() => r'b976bbb1202937390ac0ddf163292d936de23fae';

@ProviderFor(recentCompletionSessions)
final recentCompletionSessionsProvider = RecentCompletionSessionsFamily._();

final class RecentCompletionSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CompletionSession>>,
          List<CompletionSession>,
          FutureOr<List<CompletionSession>>
        >
    with
        $FutureModifier<List<CompletionSession>>,
        $FutureProvider<List<CompletionSession>> {
  RecentCompletionSessionsProvider._({
    required RecentCompletionSessionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recentCompletionSessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recentCompletionSessionsHash();

  @override
  String toString() {
    return r'recentCompletionSessionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CompletionSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CompletionSession>> create(Ref ref) {
    final argument = this.argument as String;
    return recentCompletionSessions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecentCompletionSessionsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recentCompletionSessionsHash() =>
    r'fb12ed5a81e1af5d665934663f1598ad63040ae5';

final class RecentCompletionSessionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CompletionSession>>, String> {
  RecentCompletionSessionsFamily._()
    : super(
        retry: null,
        name: r'recentCompletionSessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RecentCompletionSessionsProvider call(String checklistId) =>
      RecentCompletionSessionsProvider._(argument: checklistId, from: this);

  @override
  String toString() => r'recentCompletionSessionsProvider';
}

@ProviderFor(completionSessions)
final completionSessionsProvider = CompletionSessionsFamily._();

final class CompletionSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CompletionSession>>,
          List<CompletionSession>,
          FutureOr<List<CompletionSession>>
        >
    with
        $FutureModifier<List<CompletionSession>>,
        $FutureProvider<List<CompletionSession>> {
  CompletionSessionsProvider._({
    required CompletionSessionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'completionSessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$completionSessionsHash();

  @override
  String toString() {
    return r'completionSessionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CompletionSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CompletionSession>> create(Ref ref) {
    final argument = this.argument as String;
    return completionSessions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CompletionSessionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$completionSessionsHash() =>
    r'ede7bdf0f45528349e22aa6e1c146ecbf0a31506';

final class CompletionSessionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CompletionSession>>, String> {
  CompletionSessionsFamily._()
    : super(
        retry: null,
        name: r'completionSessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CompletionSessionsProvider call(String checklistId) =>
      CompletionSessionsProvider._(argument: checklistId, from: this);

  @override
  String toString() => r'completionSessionsProvider';
}

@ProviderFor(currentMonthCompletionSessions)
final currentMonthCompletionSessionsProvider =
    CurrentMonthCompletionSessionsFamily._();

final class CurrentMonthCompletionSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CompletionSession>>,
          List<CompletionSession>,
          FutureOr<List<CompletionSession>>
        >
    with
        $FutureModifier<List<CompletionSession>>,
        $FutureProvider<List<CompletionSession>> {
  CurrentMonthCompletionSessionsProvider._({
    required CurrentMonthCompletionSessionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'currentMonthCompletionSessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$currentMonthCompletionSessionsHash();

  @override
  String toString() {
    return r'currentMonthCompletionSessionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CompletionSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CompletionSession>> create(Ref ref) {
    final argument = this.argument as String;
    return currentMonthCompletionSessions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CurrentMonthCompletionSessionsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$currentMonthCompletionSessionsHash() =>
    r'835e01420bd9d0b8e170f65adae628e024ff5b49';

final class CurrentMonthCompletionSessionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CompletionSession>>, String> {
  CurrentMonthCompletionSessionsFamily._()
    : super(
        retry: null,
        name: r'currentMonthCompletionSessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CurrentMonthCompletionSessionsProvider call(String checklistId) =>
      CurrentMonthCompletionSessionsProvider._(
        argument: checklistId,
        from: this,
      );

  @override
  String toString() => r'currentMonthCompletionSessionsProvider';
}
