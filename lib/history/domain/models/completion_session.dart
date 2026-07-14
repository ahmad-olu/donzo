import 'package:equatable/equatable.dart';

class CompletionSession extends Equatable {
  const CompletionSession({
    required this.id,
    required this.checklistId,
    required this.completedAt,
    required this.completionPercentage,
  }) : assert(
         completionPercentage >= 0 && completionPercentage <= 1,
         'Completion percentage must be between 0 and 1.',
       );

  final String id;
  final String checklistId;
  final DateTime completedAt;
  final double completionPercentage;

  @override
  List<Object> get props => [
    id,
    checklistId,
    completedAt,
    completionPercentage,
  ];
}
