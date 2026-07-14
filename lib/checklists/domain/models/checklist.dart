import 'package:donezo/checklists/domain/models/checklist_item.dart';
import 'package:donezo/checklists/domain/models/reminder_trigger.dart';
import 'package:donezo/checklists/domain/models/reset_policy.dart';
import 'package:equatable/equatable.dart';

class Checklist extends Equatable {
  const Checklist({
    required this.id,
    required this.title,
    required this.rawItemsText,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
    this.resetPolicy = const ResetPolicy.manual(),
    this.reminderTriggers = const [],
    this.lastResetAt,
    this.lastCompletedAt,
  });

  final String id;
  final String title;
  final String rawItemsText;
  final List<ChecklistItem> items;
  final ResetPolicy resetPolicy;
  final List<ReminderTrigger> reminderTriggers;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastResetAt;
  final DateTime? lastCompletedAt;

  int get totalCount => items.length;

  int get completedCount => items.where((item) => item.isChecked).length;

  double get completionPercentage {
    if (items.isEmpty) {
      return 0;
    }

    return completedCount / totalCount;
  }

  bool get isComplete => items.isNotEmpty && completedCount == totalCount;

  Checklist copyWith({
    String? id,
    String? title,
    String? rawItemsText,
    List<ChecklistItem>? items,
    ResetPolicy? resetPolicy,
    List<ReminderTrigger>? reminderTriggers,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastResetAt,
    DateTime? lastCompletedAt,
  }) {
    return Checklist(
      id: id ?? this.id,
      title: title ?? this.title,
      rawItemsText: rawItemsText ?? this.rawItemsText,
      items: items ?? this.items,
      resetPolicy: resetPolicy ?? this.resetPolicy,
      reminderTriggers: reminderTriggers ?? this.reminderTriggers,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastResetAt: lastResetAt ?? this.lastResetAt,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    rawItemsText,
    items,
    resetPolicy,
    reminderTriggers,
    createdAt,
    updatedAt,
    lastResetAt,
    lastCompletedAt,
  ];
}
