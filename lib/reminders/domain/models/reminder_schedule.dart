import 'package:donezo/checklists/domain/models/reminder_trigger.dart';
import 'package:equatable/equatable.dart';

class ReminderSchedule extends Equatable {
  const ReminderSchedule({
    required this.checklistId,
    required this.triggers,
  });

  final String checklistId;
  final List<ReminderTrigger> triggers;

  @override
  List<Object> get props => [checklistId, triggers];
}
