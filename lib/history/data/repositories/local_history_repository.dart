import 'package:donezo/history/data/data.dart';
import 'package:donezo/history/domain/domain.dart';

class LocalHistoryRepository implements HistoryRepository {
  const LocalHistoryRepository(this._localDataSource);

  final HistoryLocalDataSource _localDataSource;

  @override
  Future<List<CompletionSession>> readByChecklistId(String checklistId) {
    return _localDataSource.readByChecklistId(checklistId);
  }

  @override
  Future<List<CompletionSession>> readInRange({
    required String checklistId,
    required DateTime start,
    required DateTime end,
  }) {
    return _localDataSource.readInRange(
      checklistId: checklistId,
      start: start,
      end: end,
    );
  }

  @override
  Future<List<CompletionSession>> readRecent({
    required String checklistId,
    required int limit,
  }) {
    return _localDataSource.readRecent(checklistId: checklistId, limit: limit);
  }

  @override
  Future<void> save(CompletionSession session) {
    return _localDataSource.write(session);
  }
}
