import 'package:donezo/history/domain/domain.dart';

class CompletionSessionRecordMapper {
  const CompletionSessionRecordMapper._();

  static Map<String, Object?> toMap(CompletionSession session) {
    return {
      'id': session.id,
      'checklistId': session.checklistId,
      'completedAt': session.completedAt.toIso8601String(),
      'completionPercentage': session.completionPercentage,
    };
  }

  static CompletionSession fromHiveMap(Map<dynamic, dynamic> map) {
    return fromMap(Map<String, Object?>.from(map));
  }

  static CompletionSession fromMap(Map<String, Object?> map) {
    return CompletionSession(
      id: map['id']! as String,
      checklistId: map['checklistId']! as String,
      completedAt: DateTime.parse(map['completedAt']! as String),
      completionPercentage: map['completionPercentage']! as double,
    );
  }
}
