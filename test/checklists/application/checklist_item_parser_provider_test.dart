import 'package:donezo/checklists/checklists.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('checklistItemParserProvider', () {
    test('provides a ChecklistItemParser', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(checklistItemParserProvider),
        isA<ChecklistItemParser>(),
      );
    });
  });
}
