import 'package:donezo/checklists/domain/domain.dart';

abstract interface class ChecklistRepository {
  Future<List<Checklist>> readAll();

  Future<Checklist?> read(String id);

  Future<void> save(Checklist checklist);

  Future<void> delete(String id);
}
