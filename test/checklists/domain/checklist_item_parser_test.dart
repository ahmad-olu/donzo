import 'package:donezo/checklists/checklists.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChecklistItemParser', () {
    test('parses one checklist item per non-empty line', () {
      var id = 0;
      final parser = ChecklistItemParser(idFactory: () => 'item-${++id}');

      final items = parser.parse('Keys\nWallet\n\nPhone');

      expect(
        items,
        equals([
          const ChecklistItem(id: 'item-1', text: 'Keys'),
          const ChecklistItem(id: 'item-2', text: 'Wallet'),
          const ChecklistItem(id: 'item-3', text: 'Phone'),
        ]),
      );
    });

    test('trims whitespace around item text', () {
      final parser = ChecklistItemParser(idFactory: () => 'item-id');

      final items = parser.parse('  Lock door  \n\tPack charger\t');

      expect(items.map((item) => item.text), ['Lock door', 'Pack charger']);
    });

    test('preserves duplicate items as separate checklist items', () {
      var id = 0;
      final parser = ChecklistItemParser(idFactory: () => 'item-${++id}');

      final items = parser.parse('Passport\nPassport');

      expect(items, hasLength(2));
      expect(items[0].text, equals(items[1].text));
      expect(items[0].id, isNot(equals(items[1].id)));
    });

    test('counts non-empty pasted lines for large checklist validation', () {
      final parser = ChecklistItemParser(idFactory: () => 'item-id');
      final rawText = List.generate(
        ChecklistItemParser.maxItemCount + 1,
        (index) => 'Item $index',
      ).join('\n');

      expect(parser.countItems(rawText), ChecklistItemParser.maxItemCount + 1);
      expect(parser.exceedsMaxItemCount(rawText), isTrue);
    });
  });
}
