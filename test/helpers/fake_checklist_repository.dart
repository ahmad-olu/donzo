import 'package:donezo/checklists/checklists.dart';

class FakeChecklistRepository implements ChecklistRepository {
  FakeChecklistRepository({List<Checklist>? initialChecklists})
    : _checklists = {
        for (final checklist in initialChecklists ?? <Checklist>[])
          checklist.id: checklist,
      };

  final Map<String, Checklist> _checklists;

  List<Checklist> get savedChecklists => _checklists.values.toList();

  @override
  Future<void> delete(String id) async {
    _checklists.remove(id);
  }

  @override
  Future<Checklist?> read(String id) async {
    return _checklists[id];
  }

  @override
  Future<List<Checklist>> readAll() async {
    return _checklists.values.toList();
  }

  @override
  Future<void> save(Checklist checklist) async {
    _checklists[checklist.id] = checklist;
  }
}
