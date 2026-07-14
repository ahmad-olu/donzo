import 'package:donezo/checklists/domain/models/checklist_item.dart';
import 'package:uuid/uuid.dart';

typedef IdFactory = String Function();

class ChecklistItemParser {
  ChecklistItemParser({IdFactory? idFactory})
    : _idFactory = idFactory ?? const Uuid().v4;

  final IdFactory _idFactory;

  List<ChecklistItem> parse(String rawText) {
    return rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) => ChecklistItem(id: _idFactory(), text: line))
        .toList(growable: false);
  }
}
