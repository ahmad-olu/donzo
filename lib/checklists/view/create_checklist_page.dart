import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateChecklistPage extends ConsumerStatefulWidget {
  const CreateChecklistPage({super.key, this.checklist});

  final Checklist? checklist;

  @override
  ConsumerState<CreateChecklistPage> createState() =>
      _CreateChecklistPageState();
}

class _CreateChecklistPageState extends ConsumerState<CreateChecklistPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _itemsController = TextEditingController();
  final _customResetHoursController = TextEditingController(text: '24');
  ResetPolicyType _resetPolicyType = ResetPolicyType.manual;
  bool _timeReminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  final _reminderWeekdays = <int>{};

  bool get _isEditing => widget.checklist != null;

  @override
  void initState() {
    super.initState();

    final checklist = widget.checklist;
    if (checklist != null) {
      _titleController.text = checklist.title;
      _itemsController.text = checklist.rawItemsText;
      _resetPolicyType = checklist.resetPolicy.type;
      final interval = checklist.resetPolicy.interval;
      if (interval != null) {
        _customResetHoursController.text = interval.inHours.toString();
      }
      final timeTrigger = _firstTimeReminderTrigger(checklist.reminderTriggers);
      if (timeTrigger != null) {
        _timeReminderEnabled = true;
        _reminderTime = TimeOfDay(
          hour: timeTrigger.hour ?? 9,
          minute: timeTrigger.minute ?? 0,
        );
        _reminderWeekdays.addAll(timeTrigger.weekdays);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _itemsController.dispose();
    _customResetHoursController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final controller = ref.read(checklistsControllerProvider.notifier);
    final checklist = widget.checklist;
    if (checklist == null) {
      await controller.createChecklist(
        title: _titleController.text,
        rawItemsText: _itemsController.text,
        resetPolicy: _resetPolicy(),
        reminderTriggers: _reminderTriggers(),
      );
    } else {
      await controller.updateChecklist(
        checklistId: checklist.id,
        title: _titleController.text,
        rawItemsText: _itemsController.text,
        resetPolicy: _resetPolicy(),
        reminderTriggers: _reminderTriggers(),
      );
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  ResetPolicy _resetPolicy() {
    return switch (_resetPolicyType) {
      ResetPolicyType.manual => const ResetPolicy.manual(),
      ResetPolicyType.onClose => const ResetPolicy.onClose(),
      ResetPolicyType.daily => const ResetPolicy.daily(),
      ResetPolicyType.weekly => const ResetPolicy.weekly(),
      ResetPolicyType.custom => ResetPolicy.custom(
        Duration(hours: int.parse(_customResetHoursController.text)),
      ),
    };
  }

  List<ReminderTrigger> _reminderTriggers() {
    if (!_timeReminderEnabled) {
      return const [];
    }

    return [
      ReminderTrigger.time(
        hour: _reminderTime.hour,
        minute: _reminderTime.minute,
        weekdays: _reminderWeekdays.toList()..sort(),
      ),
    ];
  }

  Future<void> _pickReminderTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (pickedTime != null) {
      setState(() => _reminderTime = pickedTime);
    }
  }

  ReminderTrigger? _firstTimeReminderTrigger(List<ReminderTrigger> triggers) {
    for (final trigger in triggers) {
      if (trigger.type == ReminderTriggerType.time) {
        return trigger;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSaving = ref.watch(checklistsControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? l10n.editChecklistTitle : l10n.createChecklistTitle,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: isSaving ? null : _save,
            child: Text(
              _isEditing
                  ? l10n.updateChecklistAction
                  : l10n.saveChecklistAction,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            key: const ValueKey('createChecklistFormList'),
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.checklistTitleLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.checklistTitleRequired;
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _itemsController,
                minLines: 10,
                maxLines: 18,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  alignLabelWithHint: true,
                  labelText: l10n.checklistItemsLabel,
                  helperMaxLines: 6,
                  helperText: l10n.checklistItemsHelper,
                  hintText: l10n.checklistItemsHint,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final parser = ref.read(checklistItemParserProvider);
                  if (parser.exceedsMaxItemCount(value ?? '')) {
                    return l10n.checklistItemsTooMany(
                      ChecklistItemParser.maxItemCount,
                    );
                  }

                  final items = parser.parse(value ?? '');
                  if (items.isEmpty) {
                    return l10n.checklistItemsRequired;
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ResetPolicyType>(
                initialValue: _resetPolicyType,
                decoration: InputDecoration(
                  labelText: l10n.resetPolicyLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final type in ResetPolicyType.values)
                    DropdownMenuItem(
                      value: type,
                      child: Text(_resetPolicyLabel(l10n, type)),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() => _resetPolicyType = value);
                },
              ),
              if (_resetPolicyType == ResetPolicyType.custom) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _customResetHoursController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.customResetHoursLabel,
                    helperText: l10n.customResetHoursHelper,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_resetPolicyType != ResetPolicyType.custom) {
                      return null;
                    }

                    final hours = int.tryParse(value ?? '');
                    if (hours == null || hours <= 0) {
                      return l10n.customResetHoursRequired;
                    }

                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),
              _ReminderSection(
                enabled: _timeReminderEnabled,
                time: _reminderTime,
                weekdays: _reminderWeekdays,
                onEnabledChanged: (value) {
                  setState(() => _timeReminderEnabled = value);
                },
                onPickTime: _pickReminderTime,
                onWeekdayToggled: (weekday) {
                  setState(() {
                    if (_reminderWeekdays.contains(weekday)) {
                      _reminderWeekdays.remove(weekday);
                    } else {
                      _reminderWeekdays.add(weekday);
                    }
                  });
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _resetPolicyLabel(AppLocalizations l10n, ResetPolicyType type) {
    return switch (type) {
      ResetPolicyType.manual => l10n.resetPolicyManual,
      ResetPolicyType.onClose => l10n.resetPolicyOnClose,
      ResetPolicyType.daily => l10n.resetPolicyDaily,
      ResetPolicyType.weekly => l10n.resetPolicyWeekly,
      ResetPolicyType.custom => l10n.resetPolicyCustom,
    };
  }
}

class _ReminderSection extends StatelessWidget {
  const _ReminderSection({
    required this.enabled,
    required this.time,
    required this.weekdays,
    required this.onEnabledChanged,
    required this.onPickTime,
    required this.onWeekdayToggled,
  });

  final bool enabled;
  final TimeOfDay time;
  final Set<int> weekdays;
  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback onPickTime;
  final ValueChanged<int> onWeekdayToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.notifications_none, color: colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reminderSectionTitle,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.reminderSectionMessage,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: enabled,
              title: Text(l10n.timeReminderToggle),
              onChanged: onEnabledChanged,
            ),
            if (enabled) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: onPickTime,
                icon: const Icon(Icons.schedule),
                label: Text(l10n.timeReminderPickTime(time.format(context))),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.timeReminderWeekdaysLabel,
                style: textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final weekday in _weekdays)
                    FilterChip(
                      label: Text(_weekdayLabel(l10n, weekday)),
                      selected: weekdays.contains(weekday),
                      onSelected: (_) => onWeekdayToggled(weekday),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                weekdays.isEmpty
                    ? l10n.timeReminderEveryDay
                    : l10n.timeReminderSelectedDays,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static const _weekdays = [1, 2, 3, 4, 5, 6, 7];

  String _weekdayLabel(AppLocalizations l10n, int weekday) {
    return switch (weekday) {
      1 => l10n.weekdayMondayShort,
      2 => l10n.weekdayTuesdayShort,
      3 => l10n.weekdayWednesdayShort,
      4 => l10n.weekdayThursdayShort,
      5 => l10n.weekdayFridayShort,
      6 => l10n.weekdaySaturdayShort,
      7 => l10n.weekdaySundayShort,
      _ => '',
    };
  }
}
