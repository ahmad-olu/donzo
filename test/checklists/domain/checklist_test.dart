import 'package:donezo/checklists/checklists.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Checklist', () {
    test('calculates progress from checked items', () {
      final now = DateTime(2026, 7, 14);
      final checklist = Checklist(
        id: 'checklist-id',
        title: 'Leaving home',
        rawItemsText: 'Keys\nWallet\nPhone',
        createdAt: now,
        updatedAt: now,
        items: const [
          ChecklistItem(id: '1', text: 'Keys', isChecked: true),
          ChecklistItem(id: '2', text: 'Wallet', isChecked: true),
          ChecklistItem(id: '3', text: 'Phone'),
        ],
      );

      expect(checklist.totalCount, 3);
      expect(checklist.completedCount, 2);
      expect(checklist.completionPercentage, closeTo(0.67, 0.01));
      expect(checklist.isComplete, isFalse);
    });

    test('requires at least one checked item calculation to be complete', () {
      final now = DateTime(2026, 7, 14);
      final checklist = Checklist(
        id: 'checklist-id',
        title: 'Empty',
        rawItemsText: '',
        createdAt: now,
        updatedAt: now,
        items: const [],
      );

      expect(checklist.completionPercentage, 0);
      expect(checklist.isComplete, isFalse);
    });
  });
}
