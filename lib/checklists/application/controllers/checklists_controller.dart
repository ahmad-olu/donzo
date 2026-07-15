import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/history/history.dart';
import 'package:donezo/reminders/reminders.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'checklists_controller.g.dart';

enum ChecklistSaveOutcome {
  notSaved,
  saved,
  savedWithReminderPermissionDenied,
  savedWithGeofenceUnavailable,
}

@riverpod
class ChecklistsController extends _$ChecklistsController {
  @override
  Future<List<Checklist>> build() async {
    final repository = await ref.watch(checklistRepositoryProvider.future);
    final scheduler = ref.watch(resetPolicySchedulerProvider);
    final checklists = await _applyDueResets(
      repository: repository,
      scheduler: scheduler,
      now: DateTime.now(),
    );
    checklists.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return checklists;
  }

  Future<ChecklistSaveOutcome> createChecklist({
    required String title,
    required String rawItemsText,
    ResetPolicy resetPolicy = const ResetPolicy.manual(),
    List<ReminderTrigger> reminderTriggers = const [],
  }) async {
    final repository = await ref.read(checklistRepositoryProvider.future);
    final parser = ref.read(checklistItemParserProvider);
    if (parser.exceedsMaxItemCount(rawItemsText)) {
      return ChecklistSaveOutcome.notSaved;
    }

    final parsedItems = parser.parse(rawItemsText);
    if (parsedItems.isEmpty) {
      return ChecklistSaveOutcome.notSaved;
    }

    final now = DateTime.now();
    final checklist = Checklist(
      id: const Uuid().v4(),
      title: title.trim(),
      rawItemsText: rawItemsText,
      items: parsedItems,
      resetPolicy: resetPolicy,
      reminderTriggers: reminderTriggers,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(checklist);
    final reminderOutcome = await _rescheduleReminders(
      checklist: checklist,
    );
    ref.invalidateSelf();
    await future;
    return reminderOutcome;
  }

  Future<void> deleteChecklist(String id) async {
    final repository = await ref.read(checklistRepositoryProvider.future);
    final checklist = await repository.read(id);
    await repository.delete(id);
    if (checklist != null && checklist.reminderTriggers.isNotEmpty) {
      if (_hasTimeTriggers(checklist.reminderTriggers)) {
        await ref
            .read(reminderNotificationServiceProvider)
            .cancelChecklistReminders(id);
      }
      if (_hasLocationTriggers(checklist.reminderTriggers)) {
        await ref.read(geofenceReminderServiceProvider).unregisterChecklist(id);
      }
    }
    ref.invalidateSelf();
    await future;
  }

  Future<ChecklistSaveOutcome> updateChecklist({
    required String checklistId,
    required String title,
    required String rawItemsText,
    required ResetPolicy resetPolicy,
    required List<ReminderTrigger> reminderTriggers,
  }) async {
    final repository = await ref.read(checklistRepositoryProvider.future);
    final checklist = await repository.read(checklistId);
    if (checklist == null) {
      return ChecklistSaveOutcome.notSaved;
    }

    final parser = ref.read(checklistItemParserProvider);
    if (parser.exceedsMaxItemCount(rawItemsText)) {
      return ChecklistSaveOutcome.notSaved;
    }

    final parsedItems = parser.parse(rawItemsText);
    if (parsedItems.isEmpty) {
      return ChecklistSaveOutcome.notSaved;
    }

    final updatedChecklist = checklist.copyWith(
      title: title.trim(),
      rawItemsText: rawItemsText,
      items: _mergeExistingItemState(
        existingItems: checklist.items,
        parsedItems: parsedItems,
      ),
      resetPolicy: resetPolicy,
      reminderTriggers: reminderTriggers,
      updatedAt: DateTime.now(),
    );
    await repository.save(updatedChecklist);
    final reminderOutcome = await _rescheduleReminders(
      previousChecklist: checklist,
      checklist: updatedChecklist,
    );
    ref.invalidateSelf();
    await future;
    return reminderOutcome;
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

    final updatedItems = [
      for (final item in checklist.items)
        if (item.id == itemId) item.copyWith(isChecked: isChecked) else item,
    ];
    final updatedChecklist = checklist.copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
      lastCompletedAt: _lastCompletedAtFor(
        checklist.copyWith(items: updatedItems),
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

    final now = DateTime.now();
    await _logCompletionSession(checklist: checklist, completedAt: now);
    await repository.save(
      checklist.copyWith(
        items: [
          for (final item in checklist.items) item.copyWith(isChecked: false),
        ],
        updatedAt: now,
        lastResetAt: now,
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

  List<ChecklistItem> _mergeExistingItemState({
    required List<ChecklistItem> existingItems,
    required List<ChecklistItem> parsedItems,
  }) {
    final existingByText = <String, List<ChecklistItem>>{};
    for (final item in existingItems) {
      existingByText.putIfAbsent(item.text, () => []).add(item);
    }

    return [
      for (final parsedItem in parsedItems)
        _reuseMatchingItem(
          parsedItem: parsedItem,
          existingByText: existingByText,
        ),
    ];
  }

  ChecklistItem _reuseMatchingItem({
    required ChecklistItem parsedItem,
    required Map<String, List<ChecklistItem>> existingByText,
  }) {
    final matches = existingByText[parsedItem.text];
    if (matches == null || matches.isEmpty) {
      return parsedItem;
    }

    final existingItem = matches.removeAt(0);
    return parsedItem.copyWith(
      id: existingItem.id,
      isChecked: existingItem.isChecked,
    );
  }

  Future<List<Checklist>> _applyDueResets({
    required ChecklistRepository repository,
    required ResetPolicyScheduler scheduler,
    required DateTime now,
  }) async {
    final checklists = await repository.readAll();
    final updatedChecklists = <Checklist>[];

    for (final checklist in checklists) {
      final updatedChecklist = scheduler.applyIfDue(checklist, now);
      if (updatedChecklist != checklist) {
        await _logCompletionSession(checklist: checklist, completedAt: now);
        await repository.save(updatedChecklist);
      }
      updatedChecklists.add(updatedChecklist);
    }

    return updatedChecklists;
  }

  Future<void> _logCompletionSession({
    required Checklist checklist,
    required DateTime completedAt,
  }) async {
    final historyRepository = await ref.read(historyRepositoryProvider.future);
    await historyRepository.save(
      CompletionSession(
        id: const Uuid().v4(),
        checklistId: checklist.id,
        completedAt: completedAt,
        completionPercentage: checklist.completionPercentage,
      ),
    );
  }

  Future<ChecklistSaveOutcome> _rescheduleReminders({
    required Checklist checklist,
    Checklist? previousChecklist,
  }) async {
    final hadReminders =
        previousChecklist?.reminderTriggers.isNotEmpty ?? false;
    final hasReminders = checklist.reminderTriggers.isNotEmpty;
    if (!hadReminders && !hasReminders) {
      return ChecklistSaveOutcome.saved;
    }

    final previousTriggers = previousChecklist?.reminderTriggers ?? const [];
    if (_hasTimeTriggers(previousTriggers)) {
      final reminderService = ref.read(reminderNotificationServiceProvider);
      await reminderService.cancelChecklistReminders(checklist.id);
    }
    if (_hasLocationTriggers(previousTriggers)) {
      await ref
          .read(geofenceReminderServiceProvider)
          .unregisterChecklist(checklist.id);
    }

    if (_hasTimeTriggers(checklist.reminderTriggers)) {
      final reminderService = ref.read(reminderNotificationServiceProvider);
      final scheduled = await reminderService.scheduleChecklistTimeReminders(
        checklistId: checklist.id,
        checklistTitle: checklist.title,
        triggers: checklist.reminderTriggers,
      );
      if (!scheduled) {
        return ChecklistSaveOutcome.savedWithReminderPermissionDenied;
      }
    }

    if (_hasLocationTriggers(checklist.reminderTriggers)) {
      final status = await ref
          .read(geofenceReminderServiceProvider)
          .registerChecklistGeofences(
            checklistId: checklist.id,
            checklistTitle: checklist.title,
            triggers: checklist.reminderTriggers,
          );
      if (status == GeofenceRegistrationStatus.unavailable) {
        return ChecklistSaveOutcome.savedWithGeofenceUnavailable;
      }
    }

    return ChecklistSaveOutcome.saved;
  }

  bool _hasTimeTriggers(List<ReminderTrigger> triggers) {
    return triggers.any((trigger) => trigger.type == ReminderTriggerType.time);
  }

  bool _hasLocationTriggers(List<ReminderTrigger> triggers) {
    return triggers.any(
      (trigger) => trigger.type == ReminderTriggerType.location,
    );
  }
}
