import 'package:donezo/checklists/checklists.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ResetPolicyScheduler', () {
    const scheduler = ResetPolicyScheduler();

    test('does not reset manual checklists', () {
      final checklist = _checklist(
        resetPolicy: const ResetPolicy.manual(),
        createdAt: DateTime(2026, 7, 13, 8),
      );

      final updated = scheduler.applyIfDue(
        checklist,
        DateTime(2026, 7, 14, 8),
      );

      expect(updated, checklist);
      expect(updated.completedCount, 2);
    });

    test('resets daily checklist on a new calendar day', () {
      final now = DateTime(2026, 7, 14, 8);
      final checklist = _checklist(
        resetPolicy: const ResetPolicy.daily(),
        createdAt: DateTime(2026, 7, 13, 23),
        lastResetAt: DateTime(2026, 7, 13, 23),
      );

      final updated = scheduler.applyIfDue(checklist, now);

      expect(updated.completedCount, 0);
      expect(updated.lastResetAt, now);
    });

    test('does not reset daily checklist twice in the same calendar day', () {
      final checklist = _checklist(
        resetPolicy: const ResetPolicy.daily(),
        createdAt: DateTime(2026, 7, 13, 23),
        lastResetAt: DateTime(2026, 7, 14, 1),
      );

      final updated = scheduler.applyIfDue(
        checklist,
        DateTime(2026, 7, 14, 8),
      );

      expect(updated, checklist);
    });

    test('resets weekly checklist after seven days', () {
      final now = DateTime(2026, 7, 14, 8);
      final checklist = _checklist(
        resetPolicy: const ResetPolicy.weekly(),
        createdAt: DateTime(2026, 7, 7, 8),
        lastResetAt: DateTime(2026, 7, 7, 8),
      );

      final updated = scheduler.applyIfDue(checklist, now);

      expect(updated.completedCount, 0);
      expect(updated.lastResetAt, now);
    });

    test('resets custom checklist after configured interval', () {
      final now = DateTime(2026, 7, 14, 8);
      final checklist = _checklist(
        resetPolicy: const ResetPolicy.custom(Duration(hours: 12)),
        createdAt: DateTime(2026, 7, 13, 19),
        lastResetAt: DateTime(2026, 7, 13, 19),
      );

      final updated = scheduler.applyIfDue(checklist, now);

      expect(updated.completedCount, 0);
      expect(updated.lastResetAt, now);
    });
  });
}

Checklist _checklist({
  required ResetPolicy resetPolicy,
  required DateTime createdAt,
  DateTime? lastResetAt,
}) {
  return Checklist(
    id: 'checklist-id',
    title: 'Routine',
    rawItemsText: 'One\nTwo',
    resetPolicy: resetPolicy,
    createdAt: createdAt,
    updatedAt: createdAt,
    lastResetAt: lastResetAt,
    items: const [
      ChecklistItem(id: 'item-1', text: 'One', isChecked: true),
      ChecklistItem(id: 'item-2', text: 'Two', isChecked: true),
    ],
  );
}
