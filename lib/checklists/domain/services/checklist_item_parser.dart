import 'package:donezo/checklists/domain/models/checklist_item.dart';
import 'package:uuid/uuid.dart';

typedef IdFactory = String Function();

class ChecklistItemParser {
  ChecklistItemParser({IdFactory? idFactory})
    : _idFactory = idFactory ?? const Uuid().v4;

  static const maxItemCount = 200;

  final IdFactory _idFactory;

  int countItems(String rawText) {
    return rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .length;
  }

  bool exceedsMaxItemCount(String rawText) {
    return countItems(rawText) > maxItemCount;
  }

  List<ChecklistItem> parse(String rawText) {
    return rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) => ChecklistItem(id: _idFactory(), text: line))
        .toList(growable: false);
  }
}
