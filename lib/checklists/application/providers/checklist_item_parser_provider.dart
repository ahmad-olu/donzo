import 'package:donezo/checklists/data/data.dart';
import 'package:donezo/checklists/domain/domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'checklist_item_parser_provider.g.dart';

@riverpod
ChecklistItemParser checklistItemParser(Ref ref) {
  return ChecklistItemParser();
}

@riverpod
ResetPolicyScheduler resetPolicyScheduler(Ref ref) {
  return const ResetPolicyScheduler();
}

@riverpod
Future<ChecklistLocalDataSource> checklistLocalDataSource(Ref ref) {
  return HiveChecklistLocalDataSource.open();
}

@riverpod
Future<ChecklistRepository> checklistRepository(Ref ref) async {
  final localDataSource = await ref.watch(
    checklistLocalDataSourceProvider.future,
  );
  return LocalChecklistRepository(localDataSource);
}
