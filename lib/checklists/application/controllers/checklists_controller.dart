import 'package:donezo/checklists/checklists.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'checklists_controller.g.dart';

@riverpod
class ChecklistsController extends _$ChecklistsController {
  @override
  Future<List<Checklist>> build() async {
    final repository = await ref.watch(checklistRepositoryProvider.future);
    final checklists = await repository.readAll();
    checklists.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return checklists;
  }

  Future<void> createChecklist({
    required String title,
    required String rawItemsText,
    ResetPolicy resetPolicy = const ResetPolicy.manual(),
  }) async {
    final repository = await ref.read(checklistRepositoryProvider.future);
    final parser = ref.read(checklistItemParserProvider);
    final now = DateTime.now();
    final checklist = Checklist(
      id: const Uuid().v4(),
      title: title.trim(),
      rawItemsText: rawItemsText,
      items: parser.parse(rawItemsText),
      resetPolicy: resetPolicy,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(checklist);
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteChecklist(String id) async {
    final repository = await ref.read(checklistRepositoryProvider.future);
    await repository.delete(id);
    ref.invalidateSelf();
    await future;
  }

  Future<void> toggleItem({
    required String checklistId,
    required String itemId,
    required bool isChecked,
  }) async {
    final repository = await ref.read(checklistRepositoryProvider.future);
    final checklist = await repository.read(checklistId);
    if (checklist == null) {
      return;
    }

    final updatedChecklist = checklist.copyWith(
      items: [
        for (final item in checklist.items)
          if (item.id == itemId) item.copyWith(isChecked: isChecked) else item,
      ],
      updatedAt: DateTime.now(),
      lastCompletedAt: _lastCompletedAtFor(
        checklist.copyWith(
          items: [
            for (final item in checklist.items)
              if (item.id == itemId)
                item.copyWith(isChecked: isChecked)
              else
                item,
          ],
        ),
      ),
    );

    await repository.save(updatedChecklist);
    ref.invalidateSelf();
    await future;
  }

  Future<void> resetChecklist(String checklistId) async {
    final repository = await ref.read(checklistRepositoryProvider.future);
    final checklist = await repository.read(checklistId);
    if (checklist == null) {
      return;
    }

    await repository.save(
      checklist.copyWith(
        items: [
          for (final item in checklist.items) item.copyWith(isChecked: false),
        ],
        updatedAt: DateTime.now(),
        lastResetAt: DateTime.now(),
      ),
    );
    ref.invalidateSelf();
    await future;
  }

  DateTime? _lastCompletedAtFor(Checklist checklist) {
    if (!checklist.isComplete) {
      return checklist.lastCompletedAt;
    }

    return DateTime.now();
  }
}
