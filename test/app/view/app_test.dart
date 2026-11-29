import 'package:donezo/app/app.dart';
import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/history/history.dart';
import 'package:donezo/reminders/reminders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_checklist_repository.dart';
import '../../helpers/fake_history_repository.dart';

void main() {
  group('App', () {
    testWidgets('renders ChecklistsHomePage', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reminderNotificationClientProvider.overrideWith(
              (ref) => _FakeReminderNotificationClient(),
            ),
          ],
          child: const App(),
        ),
      );
      expect(find.byType(ChecklistsHomePage), findsOneWidget);
    });

    testWidgets('renders with the dark theme', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(
        () => tester.platformDispatcher.platformBrightnessTestValue =
            Brightness.light,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reminderNotificationClientProvider.overrideWith(
              (ref) => _FakeReminderNotificationClient(),
            ),
          ],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        Theme.of(tester.element(find.byType(ChecklistsHomePage))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('opens checklist detail from notification tap payload', (
      tester,
    ) async {
      final reminderClient = _FakeReminderNotificationClient();
      final now = DateTime(2026, 7, 14);
      final checklistRepository = FakeChecklistRepository(
        initialChecklists: [
          Checklist(
            id: 'checklist-id',
            title: 'Pack bag',
            rawItemsText: 'Laptop',
            createdAt: now,
            updatedAt: now,
            items: const [ChecklistItem(id: 'item-1', text: 'Laptop')],
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith(
              (ref) => checklistRepository,
            ),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
            reminderNotificationClientProvider.overrideWith(
              (ref) => reminderClient,
            ),
          ],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();

      reminderClient.tap('checklist:checklist-id');
      await tester.pumpAndSettle();

      expect(find.text('Pack bag'), findsOneWidget);
      expect(find.text('0/1 done'), findsOneWidget);
      expect(find.text('Laptop'), findsOneWidget);
    });
  });
}

class _FakeReminderNotificationClient implements ReminderNotificationClient {
  ReminderNotificationTapHandler? _onTap;

  void tap(String payload) {
    _onTap?.call(payload);
  }

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> initialize({
    required ReminderNotificationTapHandler? onTap,
  }) async {
    _onTap = onTap;
  }

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime scheduledAt,
    required ReminderNotificationRepeat repeat,
  }) async {}

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {}
}
