import 'package:donezo/checklists/data/data.dart';
import 'package:donezo/checklists/domain/domain.dart';
import 'package:hive_ce/hive.dart';

abstract interface class ChecklistLocalDataSource {
  Future<List<Checklist>> readAll();

  Future<Checklist?> read(String id);

  Future<void> write(Checklist checklist);

  Future<void> delete(String id);
}

class HiveChecklistLocalDataSource implements ChecklistLocalDataSource {
  HiveChecklistLocalDataSource(this._box);

  static const boxName = 'checklists';

  final Box<Map<dynamic, dynamic>> _box;

  static Future<HiveChecklistLocalDataSource> open() async {
    final box = await Hive.openBox<Map<dynamic, dynamic>>(boxName);
    return HiveChecklistLocalDataSource(box);
  }

  @override
  Future<List<Checklist>> readAll() async {
    final checklists = <Checklist>[];
    for (final value in _box.values) {
      try {
        checklists.add(ChecklistRecordMapper.fromHiveMap(value));
      } on Object catch (_) {
        // Ignore legacy records with an incompatible shape.
      }
    }
    return checklists;
  }

  @override
  Future<Checklist?> read(String id) async {
    final value = _box.get(id);
    if (value == null) {
      return null;
    }

    try {
      return ChecklistRecordMapper.fromHiveMap(value);
    } on Object catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(Checklist checklist) async {
    await _box.put(checklist.id, ChecklistRecordMapper.toMap(checklist));
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
