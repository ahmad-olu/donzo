import 'package:donezo/checklists/data/data.dart';
import 'package:donezo/checklists/domain/domain.dart';

class LocalChecklistRepository implements ChecklistRepository {
  const LocalChecklistRepository(this._localDataSource);

  final ChecklistLocalDataSource _localDataSource;

  @override
  Future<void> delete(String id) {
    return _localDataSource.delete(id);
  }

  @override
  Future<Checklist?> read(String id) {
    return _localDataSource.read(id);
  }

  @override
  Future<List<Checklist>> readAll() {
    return _localDataSource.readAll();
  }

  @override
  Future<void> save(Checklist checklist) {
    return _localDataSource.write(checklist);
  }
}
