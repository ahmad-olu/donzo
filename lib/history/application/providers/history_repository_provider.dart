import 'package:donezo/history/data/data.dart';
import 'package:donezo/history/domain/domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'history_repository_provider.g.dart';

@riverpod
Future<HistoryLocalDataSource> historyLocalDataSource(Ref ref) {
  return HiveHistoryLocalDataSource.open();
}

@riverpod
Future<HistoryRepository> historyRepository(Ref ref) async {
  final localDataSource = await ref.watch(
    historyLocalDataSourceProvider.future,
  );
  return LocalHistoryRepository(localDataSource);
}

@riverpod
Future<List<CompletionSession>> recentCompletionSessions(
  Ref ref,
  String checklistId,
) async {
  final repository = await ref.watch(historyRepositoryProvider.future);
  return repository.readRecent(checklistId: checklistId, limit: 5);
}

@riverpod
Future<List<CompletionSession>> completionSessions(
  Ref ref,
  String checklistId,
) async {
  final repository = await ref.watch(historyRepositoryProvider.future);
  return repository.readByChecklistId(checklistId);
}

@riverpod
Future<List<CompletionSession>> currentMonthCompletionSessions(
  Ref ref,
  String checklistId,
) async {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month);
  final end = DateTime(now.year, now.month + 1);
  final repository = await ref.watch(historyRepositoryProvider.future);
  return repository.readInRange(
    checklistId: checklistId,
    start: start,
    end: end,
  );
}
