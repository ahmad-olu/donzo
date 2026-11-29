import 'package:donezo/history/data/data.dart';
import 'package:donezo/history/domain/domain.dart';
import 'package:hive_ce/hive.dart';

abstract interface class HistoryLocalDataSource {
  Future<void> write(CompletionSession session);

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

class HiveHistoryLocalDataSource implements HistoryLocalDataSource {
  HiveHistoryLocalDataSource(this._box);

  static const boxName = 'completion_sessions';

  final Box<Map<dynamic, dynamic>> _box;

  static Future<HiveHistoryLocalDataSource> open() async {
    final box = await Hive.openBox<Map<dynamic, dynamic>>(boxName);
    return HiveHistoryLocalDataSource(box);
  }

  @override
  Future<void> write(CompletionSession session) async {
    await _box.put(session.id, CompletionSessionRecordMapper.toMap(session));
  }

  @override
  Future<List<CompletionSession>> readByChecklistId(String checklistId) async {
    final sessions = <CompletionSession>[];
    for (final value in _box.values) {
      try {
        final session = CompletionSessionRecordMapper.fromHiveMap(value);
        if (session.checklistId == checklistId) {
          sessions.add(session);
        }
      } on Object catch (_) {
        // Ignore legacy records with an incompatible shape.
      }
    }
    sessions.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return sessions;
  }

  @override
  Future<List<CompletionSession>> readRecent({
    required String checklistId,
    required int limit,
  }) async {
    return (await readByChecklistId(checklistId)).take(limit).toList();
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
}
