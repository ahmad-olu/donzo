import 'package:donezo/history/history.dart';

class FakeHistoryRepository implements HistoryRepository {
  final _sessions = <CompletionSession>[];

  List<CompletionSession> get savedSessions => List.unmodifiable(_sessions);

  @override
  Future<List<CompletionSession>> readByChecklistId(String checklistId) async {
    final sessions =
        _sessions
            .where((session) => session.checklistId == checklistId)
            .toList()
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return sessions;
  }

  @override
  Future<List<CompletionSession>> readInRange({
    required String checklistId,
    required DateTime start,
    required DateTime end,
  }) async {
    return (await readByChecklistId(checklistId))
        .where(
          (session) =>
              !session.completedAt.isBefore(start) &&
              session.completedAt.isBefore(end),
        )
        .toList();
  }

  @override
  Future<List<CompletionSession>> readRecent({
    required String checklistId,
    required int limit,
  }) async {
    return (await readByChecklistId(checklistId)).take(limit).toList();
  }

  @override
  Future<void> save(CompletionSession session) async {
    _sessions.add(session);
  }
}
