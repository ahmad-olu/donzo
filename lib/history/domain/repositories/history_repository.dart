import 'package:donezo/history/domain/domain.dart';

abstract interface class HistoryRepository {
  Future<void> save(CompletionSession session);

  Future<List<CompletionSession>> readByChecklistId(String checklistId);

  Future<List<CompletionSession>> readInRange({
    required String checklistId,
    required DateTime start,
    required DateTime end,
  });

  Future<List<CompletionSession>> readRecent({
    required String checklistId,
    required int limit,
  });
}
