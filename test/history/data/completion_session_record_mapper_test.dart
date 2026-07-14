import 'package:donezo/history/history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CompletionSessionRecordMapper', () {
    test('round-trips through a plain map', () {
      final session = CompletionSession(
        id: 'session-id',
        checklistId: 'checklist-id',
        completedAt: DateTime(2026, 7, 14, 12),
        completionPercentage: 0.75,
      );

      final map = CompletionSessionRecordMapper.toMap(session);

      expect(CompletionSessionRecordMapper.fromMap(map), equals(session));
    });
  });
}
