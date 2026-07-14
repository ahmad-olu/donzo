import 'package:donezo/checklists/checklists.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChecklistRecordMapper', () {
    test('round-trips a checklist through a plain map', () {
      final now = DateTime(2026, 7, 14, 12, 30);
      final checklist = Checklist(
        id: 'checklist-id',
        title: 'Pack bag',
        rawItemsText: 'Laptop\nCharger',
        resetPolicy: const ResetPolicy.custom(Duration(hours: 12)),
        reminderTriggers: [
          ReminderTrigger.time(hour: 8, minute: 15, weekdays: const [1, 3, 5]),
          ReminderTrigger.location(
            latitude: 6.5244,
            longitude: 3.3792,
            radiusMeters: 150,
            event: LocationTriggerEvent.exit,
            label: 'Home',
          ),
        ],
        createdAt: now,
        updatedAt: now,
        lastResetAt: now,
        lastCompletedAt: now,
        items: const [
          ChecklistItem(id: 'item-1', text: 'Laptop', isChecked: true),
          ChecklistItem(id: 'item-2', text: 'Charger'),
        ],
      );

      final map = ChecklistRecordMapper.toMap(checklist);

      expect(ChecklistRecordMapper.fromMap(map), equals(checklist));
    });
  });
}
