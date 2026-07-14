// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklists_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ChecklistsController)
final checklistsControllerProvider = ChecklistsControllerProvider._();

final class ChecklistsControllerProvider
    extends $AsyncNotifierProvider<ChecklistsController, List<Checklist>> {
  ChecklistsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checklistsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checklistsControllerHash();

  @$internal
  @override
  ChecklistsController create() => ChecklistsController();
}

String _$checklistsControllerHash() =>
    r'b3e4933a6c6115045ecf141282a7c8862692389c';

abstract class _$ChecklistsController extends $AsyncNotifier<List<Checklist>> {
  FutureOr<List<Checklist>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Checklist>>, List<Checklist>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Checklist>>, List<Checklist>>,
              AsyncValue<List<Checklist>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
