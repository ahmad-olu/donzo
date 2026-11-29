import 'package:donezo/checklists/data/datasources/checklist_local_data_source.dart';
import 'package:donezo/checklists/domain/models/checklist.dart';
import 'package:donezo/checklists/domain/models/checklist_item.dart';
import 'package:donezo/checklists/domain/models/reset_policy.dart';

/// Adds representative data to a fresh development install.
///
/// This intentionally does nothing when the checklist box already contains
/// data, so it never overwrites a developer's or tester's local changes.
Future<void> seedDevelopmentData() async {
  final dataSource = await HiveChecklistLocalDataSource.open();
  if ((await dataSource.readAll()).isNotEmpty) {
    return;
  }

  final now = DateTime.now();
  for (var index = 0; index < _seedDefinitions.length; index++) {
    final definition = _seedDefinitions[index];
    final createdAt = now.subtract(Duration(days: 20 - index));
    final items = [
      for (var itemIndex = 0; itemIndex < definition.items.length; itemIndex++)
        ChecklistItem(
          id: 'seed-${index + 1}-item-${itemIndex + 1}',
          text: definition.items[itemIndex],
          isChecked: definition.checkedItems.contains(itemIndex),
        ),
    ];
    final updatedAt = createdAt.add(Duration(hours: index % 8));

    await dataSource.write(
      Checklist(
        id: 'seed-checklist-${index + 1}',
        title: definition.title,
        rawItemsText: definition.items.join('\n'),
        items: items,
        resetPolicy: definition.resetPolicy,
        createdAt: createdAt,
        updatedAt: updatedAt,
        lastCompletedAt: definition.checkedItems.length == items.length
            ? updatedAt
            : null,
      ),
    );
  }
}

class _SeedDefinition {
  const _SeedDefinition(
    this.title,
    this.items, {
    this.resetPolicy = const ResetPolicy.manual(),
    this.checkedItems = const <int>{},
  });

  final String title;
  final List<String> items;
  final ResetPolicy resetPolicy;
  final Set<int> checkedItems;
}

const _seedDefinitions = <_SeedDefinition>[
  _SeedDefinition(
    'Morning routine',
    [
      'Drink water',
      'Make the bed',
      'Stretch for 5 minutes',
      "Review today's plan",
    ],
    resetPolicy: ResetPolicy.daily(),
    checkedItems: {0, 1},
  ),
  _SeedDefinition(
    'Evening wind-down',
    ['Put devices on charge', 'Prepare clothes for tomorrow', 'Read 10 pages'],
    resetPolicy: ResetPolicy.daily(),
    checkedItems: {0, 1, 2},
  ),
  _SeedDefinition(
    'Weekly meal prep',
    [
      'Choose recipes',
      'Make a grocery list',
      'Shop for ingredients',
      'Cook two staples',
      'Portion meals',
    ],
    resetPolicy: ResetPolicy.weekly(),
    checkedItems: {0, 1, 2},
  ),
  _SeedDefinition(
    'Grocery run',
    [
      'Fresh fruit',
      'Vegetables',
      'Rice or pasta',
      'Eggs',
      'Household supplies',
    ],
    checkedItems: {0, 1, 3},
  ),
  _SeedDefinition(
    'Deep clean apartment',
    [
      'Clear surfaces',
      'Vacuum floors',
      'Clean the bathroom',
      'Change bed sheets',
      'Take out rubbish',
    ],
    resetPolicy: ResetPolicy.weekly(),
    checkedItems: {0, 1},
  ),
  _SeedDefinition(
    'Workday shutdown',
    [
      'Update task notes',
      'Close open tabs',
      "Plan tomorrow's top three",
      'Tidy the desk',
    ],
    resetPolicy: ResetPolicy.daily(),
    checkedItems: {0, 1, 2, 3},
  ),
  _SeedDefinition(
    'Project launch checklist',
    [
      'Confirm release scope',
      'Run automated tests',
      'Create release notes',
      'Deploy staging',
      'Verify production',
    ],
    checkedItems: {0, 1, 2},
  ),
  _SeedDefinition(
    'Monthly budget review',
    [
      'Review account balances',
      'Categorise expenses',
      'Pay outstanding bills',
      'Move money to savings',
    ],
    resetPolicy: ResetPolicy.custom(Duration(days: 30)),
    checkedItems: {0, 1},
  ),
  _SeedDefinition(
    'Fitness session',
    ['Warm up', 'Strength training', 'Cool down', 'Log the workout'],
    resetPolicy: ResetPolicy.onClose(),
    checkedItems: {0, 1},
  ),
  _SeedDefinition(
    'Travel packing',
    [
      'Passport and ID',
      'Chargers',
      'Toiletries',
      'Medication',
      'Comfortable shoes',
      'Travel documents',
    ],
    checkedItems: {0, 1, 2, 3},
  ),
  _SeedDefinition(
    'Before leaving home',
    [
      'Switch off appliances',
      'Lock windows',
      'Water plants',
      'Lock the front door',
    ],
    resetPolicy: ResetPolicy.onClose(),
    checkedItems: {0, 1, 2},
  ),
  _SeedDefinition(
    'Learning session',
    [
      'Choose one topic',
      'Study for 25 minutes',
      'Write a short summary',
      'Record the next question',
    ],
    resetPolicy: ResetPolicy.daily(),
    checkedItems: {0, 1},
  ),
  _SeedDefinition(
    'Health habits',
    ['Take vitamins', 'Walk outside', 'Drink enough water', 'Sleep on time'],
    resetPolicy: ResetPolicy.daily(),
    checkedItems: {0, 2},
  ),
  _SeedDefinition(
    'Content publishing',
    [
      'Draft the outline',
      'Write the first version',
      'Add images',
      'Proofread',
      'Schedule the post',
    ],
    checkedItems: {0, 1, 2},
  ),
  _SeedDefinition(
    'Car maintenance',
    [
      'Check tyre pressure',
      'Check engine oil',
      'Clean the interior',
      'Book the next service',
    ],
    resetPolicy: ResetPolicy.custom(Duration(days: 30)),
    checkedItems: {0, 1},
  ),
  _SeedDefinition(
    'Home admin',
    [
      'Sort incoming mail',
      'Back up important documents',
      'Check subscriptions',
      'File receipts',
    ],
    resetPolicy: ResetPolicy.weekly(),
    checkedItems: {0, 1, 2, 3},
  ),
  _SeedDefinition(
    'Focus sprint',
    [
      'Define the single outcome',
      'Remove distractions',
      'Work for 45 minutes',
      'Take a proper break',
    ],
    resetPolicy: ResetPolicy.onClose(),
    checkedItems: {0, 1},
  ),
  _SeedDefinition(
    'Weekend plans',
    [
      'Choose one social plan',
      'Plan one outdoor activity',
      'Leave space to rest',
    ],
    resetPolicy: ResetPolicy.weekly(),
    checkedItems: {0},
  ),
  _SeedDefinition(
    'Digital tidy-up',
    [
      'Clear downloads folder',
      'Remove unused apps',
      'Organise photos',
      'Review notification settings',
    ],
    checkedItems: {0, 1, 2},
  ),
  _SeedDefinition(
    'Things to remember',
    [
      'Call Mum',
      'Reply to the important message',
      'Book the appointment',
      'Celebrate a small win',
    ],
    checkedItems: {0, 1},
  ),
];
