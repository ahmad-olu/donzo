import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/history/history.dart';
import 'package:donezo/reminders/reminders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_checklist_repository.dart';
import '../../helpers/fake_history_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('ChecklistsHomePage', () {
    testWidgets('renders empty state when there are no checklists', (
      tester,
    ) async {
      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith(
              (ref) => FakeChecklistRepository(),
            ),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No checklists yet'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(
        tester.getSize(find.byTooltip('Create checklist')).width,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('creates a checklist from pasted lines', (tester) async {
      final repository = FakeChecklistRepository();
      final historyRepository = FakeHistoryRepository();

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Leaving home');
      await tester.enterText(
        find.byType(TextFormField).last,
        'Keys\nWallet\nPhone',
      );
      await tester.drag(
        find.byKey(const ValueKey('createChecklistFormList')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reminders'), findsOneWidget);
      expect(find.text('Time reminder'), findsOneWidget);

      await tester.tap(find.text('Save checklist'));
      await tester.pumpAndSettle();

      expect(find.text('Leaving home'), findsOneWidget);
      expect(find.text('0/3 done'), findsOneWidget);
      expect(repository.savedChecklists.single.items, hasLength(3));
    });

    testWidgets('saves a time reminder with selected weekdays', (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = FakeChecklistRepository();
      final historyRepository = FakeHistoryRepository();

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Morning');
      await tester.enterText(find.byType(TextFormField).last, 'Water\nKeys');
      await tester.drag(
        find.byKey(const ValueKey('createChecklistFormList')),
        const Offset(0, -560),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SwitchListTile, 'Time reminder'));
      await tester.pumpAndSettle();
      expect(find.text('Mon'), findsOneWidget);
      await tester.tap(find.text('Mon'));
      await tester.tap(find.text('Wed'));
      await tester.pumpAndSettle();

      expect(find.text('Time: 9:00 AM'), findsOneWidget);
      expect(find.text('Repeats on selected days.'), findsOneWidget);

      await tester.tap(find.text('Save checklist'));
      await tester.pumpAndSettle();

      final trigger = repository.savedChecklists.single.reminderTriggers.single;
      expect(trigger.type, ReminderTriggerType.time);
      expect(trigger.hour, 9);
      expect(trigger.minute, 0);
      expect(trigger.weekdays, [1, 3]);
    });

    testWidgets('warns when notification permission is denied', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = FakeChecklistRepository();
      final historyRepository = FakeHistoryRepository();
      final reminderClient = _FakeReminderNotificationClient(
        permissionsGranted: false,
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
            reminderNotificationClientProvider.overrideWith(
              (ref) => reminderClient,
            ),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Morning');
      await tester.enterText(find.byType(TextFormField).last, 'Water\nKeys');
      await tester.drag(
        find.byKey(const ValueKey('createChecklistFormList')),
        const Offset(0, -560),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SwitchListTile, 'Time reminder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save checklist'));
      await tester.pumpAndSettle();

      expect(repository.savedChecklists, hasLength(1));
      expect(reminderClient.permissionRequestCount, 1);
      expect(reminderClient.scheduledRequests, isEmpty);
      const deniedMessage =
          'Checklist saved, but reminders are off because notification '
          'permission was denied.';
      expect(find.text(deniedMessage), findsOneWidget);
    });

    testWidgets('saves a location reminder from current location', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = FakeChecklistRepository();
      final historyRepository = FakeHistoryRepository();
      final locationClient = _FakeLocationReminderClient(
        location: const CapturedLocation(
          latitude: 6.5244,
          longitude: 3.3792,
        ),
      );
      final geofenceClient = _FakeGeofenceReminderClient();

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
            locationReminderClientProvider.overrideWith(
              (ref) => locationClient,
            ),
            geofenceReminderClientProvider.overrideWith(
              (ref) => geofenceClient,
            ),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Errand');
      await tester.enterText(find.byType(TextFormField).last, 'Buy milk');
      await tester.drag(
        find.byKey(const ValueKey('createChecklistFormList')),
        const Offset(0, -620),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Location reminder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use current location'));
      await tester.pumpAndSettle();

      expect(find.text('Location: 6.52440, 3.37920'), findsOneWidget);

      await tester.tap(find.text('Save checklist'));
      await tester.pumpAndSettle();

      final trigger = repository.savedChecklists.single.reminderTriggers.single;
      expect(trigger.type, ReminderTriggerType.location);
      expect(trigger.latitude, 6.5244);
      expect(trigger.longitude, 3.3792);
      expect(trigger.radiusMeters, 150);
      expect(trigger.locationEvent, LocationTriggerEvent.enter);
      expect(locationClient.requestPermissionCount, 0);
      expect(locationClient.getCurrentLocationCount, 1);
      expect(geofenceClient.regions, hasLength(1));
    });

    testWidgets('warns when location reminder registration is unavailable', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = FakeChecklistRepository();
      final historyRepository = FakeHistoryRepository();
      final locationClient = _FakeLocationReminderClient(
        location: const CapturedLocation(
          latitude: 6.5244,
          longitude: 3.3792,
        ),
      );
      final geofenceClient = _FakeGeofenceReminderClient(
        throwsOnRegister: true,
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
            locationReminderClientProvider.overrideWith(
              (ref) => locationClient,
            ),
            geofenceReminderClientProvider.overrideWith(
              (ref) => geofenceClient,
            ),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Errand');
      await tester.enterText(find.byType(TextFormField).last, 'Buy milk');
      await tester.drag(
        find.byKey(const ValueKey('createChecklistFormList')),
        const Offset(0, -620),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Location reminder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use current location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save checklist'));
      await tester.pumpAndSettle();

      expect(repository.savedChecklists, hasLength(1));
      const unavailableMessage =
          'Checklist saved, but location reminders could not start on '
          'this device.';
      expect(find.text(unavailableMessage), findsOneWidget);
    });

    testWidgets('validates very large pasted checklist text', (tester) async {
      final repository = FakeChecklistRepository();
      final historyRepository = FakeHistoryRepository();

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Too large');
      await tester.enterText(
        find.byType(TextFormField).last,
        _oversizedRawItemsText(),
      );
      await tester.tap(find.text('Save checklist'));
      await tester.pumpAndSettle();

      expect(
        find.text('Keep checklists to 200 items or fewer.'),
        findsOneWidget,
      );
      expect(repository.savedChecklists, isEmpty);
    });

    testWidgets('saves selected reset policy', (tester) async {
      final repository = FakeChecklistRepository();
      final historyRepository = FakeHistoryRepository();

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Morning');
      await tester.enterText(find.byType(TextFormField).last, 'Water\nKeys');
      await tester.tap(find.text('Manual').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weekly').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save checklist'));
      await tester.pumpAndSettle();

      expect(
        repository.savedChecklists.single.resetPolicy.type,
        ResetPolicyType.weekly,
      );
      expect(find.text('Reset: Weekly'), findsOneWidget);
    });

    testWidgets('renders persisted checklist progress', (tester) async {
      final now = DateTime(2026, 7, 14);
      final historyRepository = FakeHistoryRepository();
      final repository = FakeChecklistRepository(
        initialChecklists: [
          Checklist(
            id: 'checklist-id',
            title: 'Pack bag',
            rawItemsText: 'Laptop\nCharger',
            createdAt: now,
            updatedAt: now,
            items: const [
              ChecklistItem(id: 'item-1', text: 'Laptop', isChecked: true),
              ChecklistItem(id: 'item-2', text: 'Charger'),
            ],
          ),
        ],
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pack bag'), findsOneWidget);
      expect(find.text('1/2 done'), findsOneWidget);
      expect(find.text('Reset: Manual'), findsOneWidget);
      expect(find.text('No completions yet.'), findsOneWidget);
    });

    testWidgets(
      'renders reset policy and latest completion on checklist cards',
      (
        tester,
      ) async {
        final now = DateTime.now();
        final historyRepository = FakeHistoryRepository();
        await historyRepository.save(
          CompletionSession(
            id: 'session-id',
            checklistId: 'checklist-id',
            completedAt: DateTime(now.year, now.month, now.day, 9, 30),
            completionPercentage: 1,
          ),
        );
        final repository = FakeChecklistRepository(
          initialChecklists: [
            Checklist(
              id: 'checklist-id',
              title: 'Pack bag',
              rawItemsText: 'Laptop',
              resetPolicy: const ResetPolicy.daily(),
              lastResetAt: now.add(const Duration(days: 1)),
              createdAt: now,
              updatedAt: now,
              items: const [
                ChecklistItem(id: 'item-1', text: 'Laptop', isChecked: true),
              ],
            ),
          ],
        );

        await tester.pumpApp(
          const ChecklistsHomePage(),
          wrapper: (child) => ProviderScope(
            overrides: [
              checklistRepositoryProvider.overrideWith((ref) => repository),
              historyRepositoryProvider.overrideWith(
                (ref) => historyRepository,
              ),
              recentCompletionSessionsProvider.overrideWith(
                (ref, checklistId) => historyRepository.readRecent(
                  checklistId: checklistId,
                  limit: 5,
                ),
              ),
            ],
            child: child,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Reset: Daily'), findsOneWidget);
        expect(find.textContaining('Last completed'), findsOneWidget);
      },
    );

    testWidgets(
      'handles long checklist titles and item text without overflow',
      (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final now = DateTime(2026, 7, 14);
        final historyRepository = FakeHistoryRepository();
        const longTitle =
            'International travel preparation checklist '
            'with a very long destination and packing context';
        const longItem =
            'Confirm the backup passport copies, printed hotel '
            'reservation details, offline maps, transit instructions, and '
            'emergency contact packet are all packed in the front pocket';
        final repository = FakeChecklistRepository(
          initialChecklists: [
            Checklist(
              id: 'checklist-id',
              title: longTitle,
              rawItemsText: longItem,
              createdAt: now,
              updatedAt: now,
              items: const [ChecklistItem(id: 'item-1', text: longItem)],
            ),
          ],
        );

        await tester.pumpApp(
          const ChecklistsHomePage(),
          wrapper: (child) => ProviderScope(
            overrides: [
              checklistRepositoryProvider.overrideWith((ref) => repository),
              historyRepositoryProvider.overrideWith(
                (ref) => historyRepository,
              ),
            ],
            child: child,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(longTitle), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(longTitle));
        await tester.pumpAndSettle();

        expect(find.text(longItem), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('applies due scheduled reset when checklists load', (
      tester,
    ) async {
      final now = DateTime.now();
      final historyRepository = FakeHistoryRepository();
      final repository = FakeChecklistRepository(
        initialChecklists: [
          Checklist(
            id: 'checklist-id',
            title: 'Daily routine',
            rawItemsText: 'One\nTwo',
            resetPolicy: const ResetPolicy.daily(),
            createdAt: now.subtract(const Duration(days: 2)),
            updatedAt: now.subtract(const Duration(days: 2)),
            lastResetAt: now.subtract(const Duration(days: 1)),
            items: const [
              ChecklistItem(id: 'item-1', text: 'One', isChecked: true),
              ChecklistItem(id: 'item-2', text: 'Two', isChecked: true),
            ],
          ),
        ],
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.savedChecklists.single.completedCount, 0);
      expect(repository.savedChecklists.single.lastResetAt, isNotNull);
      expect(historyRepository.savedSessions.single.completionPercentage, 1);
      expect(find.text('0/2 done'), findsOneWidget);
    });

    testWidgets('confirms before deleting checklist', (tester) async {
      final now = DateTime.now();
      final historyRepository = FakeHistoryRepository();
      final repository = FakeChecklistRepository(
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

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('Delete checklist?'), findsOneWidget);
      expect(repository.savedChecklists, hasLength(1));

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(repository.savedChecklists, hasLength(1));

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(repository.savedChecklists, isEmpty);
      expect(find.text('No checklists yet'), findsOneWidget);
    });

    testWidgets('opens detail screen and toggles checklist item', (
      tester,
    ) async {
      final now = DateTime(2026, 7, 14);
      final historyRepository = FakeHistoryRepository();
      final repository = FakeChecklistRepository(
        initialChecklists: [
          Checklist(
            id: 'checklist-id',
            title: 'Pack bag',
            rawItemsText: 'Laptop\nCharger',
            createdAt: now,
            updatedAt: now,
            items: const [
              ChecklistItem(id: 'item-1', text: 'Laptop'),
              ChecklistItem(id: 'item-2', text: 'Charger'),
            ],
          ),
        ],
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pack bag'));
      await tester.pumpAndSettle();

      expect(find.text('No completion history yet.'), findsOneWidget);
      expect(find.bySemanticsLabel('Laptop, unchecked'), findsOneWidget);

      await tester.tap(find.text('Laptop'));
      await tester.pumpAndSettle();

      expect(repository.savedChecklists.single.completedCount, 1);
      expect(find.text('1/2 done'), findsOneWidget);
      expect(find.bySemanticsLabel('Laptop, checked'), findsOneWidget);
    });

    testWidgets('resets checked items from detail screen', (tester) async {
      final now = DateTime(2026, 7, 14);
      final historyRepository = FakeHistoryRepository();
      await historyRepository.save(
        CompletionSession(
          id: 'session-id',
          checklistId: 'checklist-id',
          completedAt: now,
          completionPercentage: 0.5,
        ),
      );
      await historyRepository.save(
        CompletionSession(
          id: 'old-session-id',
          checklistId: 'checklist-id',
          completedAt: DateTime(now.year, now.month).subtract(
            const Duration(days: 1),
          ),
          completionPercentage: 0.25,
        ),
      );
      final repository = FakeChecklistRepository(
        initialChecklists: [
          Checklist(
            id: 'checklist-id',
            title: 'Pack bag',
            rawItemsText: 'Laptop\nCharger',
            createdAt: now,
            updatedAt: now,
            items: const [
              ChecklistItem(id: 'item-1', text: 'Laptop', isChecked: true),
              ChecklistItem(id: 'item-2', text: 'Charger', isChecked: true),
            ],
          ),
        ],
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
            currentMonthCompletionSessionsProvider.overrideWith(
              (ref, checklistId) {
                final start = DateTime(now.year, now.month);
                final end = DateTime(now.year, now.month + 1);
                return historyRepository.readInRange(
                  checklistId: checklistId,
                  start: start,
                  end: end,
                );
              },
            ),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pack bag'));
      await tester.pumpAndSettle();

      expect(find.text('Completed 1 time. Latest: 50%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.history));
      await tester.pumpAndSettle();

      expect(find.text('Pack bag history'), findsOneWidget);
      expect(find.byKey(const ValueKey('historyTrend')), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reset now'));
      await tester.pumpAndSettle();

      expect(repository.savedChecklists.single.completedCount, 0);
      expect(historyRepository.savedSessions, hasLength(3));
      expect(historyRepository.savedSessions.last.completionPercentage, 1);
      expect(find.text('0/2 done'), findsOneWidget);
    });

    testWidgets('resets on close when reset policy is on close', (
      tester,
    ) async {
      final now = DateTime(2026, 7, 14);
      final historyRepository = FakeHistoryRepository();
      final repository = FakeChecklistRepository(
        initialChecklists: [
          Checklist(
            id: 'checklist-id',
            title: 'Pack bag',
            rawItemsText: 'Laptop\nCharger',
            resetPolicy: const ResetPolicy.onClose(),
            createdAt: now,
            updatedAt: now,
            items: const [
              ChecklistItem(id: 'item-1', text: 'Laptop', isChecked: true),
              ChecklistItem(id: 'item-2', text: 'Charger', isChecked: true),
            ],
          ),
        ],
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pack bag'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(repository.savedChecklists.single.completedCount, 0);
      expect(historyRepository.savedSessions.single.completionPercentage, 1);
      expect(find.text('0/2 done'), findsOneWidget);
    });

    testWidgets('edits checklist using original raw text', (tester) async {
      final now = DateTime(2026, 7, 14);
      final historyRepository = FakeHistoryRepository();
      final repository = FakeChecklistRepository(
        initialChecklists: [
          Checklist(
            id: 'checklist-id',
            title: 'Pack bag',
            rawItemsText: 'Laptop\nCharger',
            createdAt: now,
            updatedAt: now,
            items: const [
              ChecklistItem(id: 'item-1', text: 'Laptop', isChecked: true),
              ChecklistItem(id: 'item-2', text: 'Charger'),
            ],
          ),
        ],
      );

      await tester.pumpApp(
        const ChecklistsHomePage(),
        wrapper: (child) => ProviderScope(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith((ref) => historyRepository),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pack bag'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Edit checklist'), findsOneWidget);
      expect(find.text('Laptop\nCharger'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Travel bag');
      await tester.enterText(
        find.byType(TextFormField).last,
        'Laptop\nCharger\nPassport',
      );
      await tester.tap(find.text('Update checklist'));
      await tester.pumpAndSettle();

      final checklist = repository.savedChecklists.single;
      expect(checklist.title, 'Travel bag');
      expect(checklist.rawItemsText, 'Laptop\nCharger\nPassport');
      expect(checklist.items, hasLength(3));
      expect(checklist.items.first.id, 'item-1');
      expect(checklist.items.first.isChecked, isTrue);
    });
  });
}

String _oversizedRawItemsText() {
  return List.generate(
    ChecklistItemParser.maxItemCount + 1,
    (index) => 'Item $index',
  ).join('\n');
}

class _FakeReminderNotificationClient implements ReminderNotificationClient {
  _FakeReminderNotificationClient({required this.permissionsGranted});

  final bool permissionsGranted;
  final scheduledRequests = <ReminderNotificationRequest>[];
  int permissionRequestCount = 0;

  @override
  Future<void> initialize({
    required ReminderNotificationTapHandler? onTap,
  }) async {}

  @override
  Future<bool> requestPermissions() async {
    permissionRequestCount++;
    return permissionsGranted;
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime scheduledAt,
    required ReminderNotificationRepeat repeat,
  }) async {
    scheduledRequests.add(
      ReminderNotificationRequest(
        id: id,
        title: title,
        body: body,
        payload: payload,
        scheduledAt: scheduledAt,
        repeat: repeat,
      ),
    );
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {}

  @override
  Future<void> cancel(int id) async {}
}

class _FakeLocationReminderClient implements LocationReminderClient {
  _FakeLocationReminderClient({
    required this.location,
  });

  final CapturedLocation location;
  int requestPermissionCount = 0;
  int getCurrentLocationCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async {
    return true;
  }

  @override
  Future<LocationPermissionState> checkPermission() async {
    return LocationPermissionState.whileInUse;
  }

  @override
  Future<LocationPermissionState> requestPermission() async {
    requestPermissionCount++;
    return LocationPermissionState.whileInUse;
  }

  @override
  Future<CapturedLocation> getCurrentLocation() async {
    getCurrentLocationCount++;
    return location;
  }
}

class _FakeGeofenceReminderClient implements GeofenceReminderClient {
  _FakeGeofenceReminderClient({this.throwsOnRegister = false});

  final bool throwsOnRegister;
  List<GeofenceReminderRegion> regions = [];

  @override
  Future<void> registerRegions({
    required List<GeofenceReminderRegion> regions,
    required GeofenceReminderTriggerHandler onTriggered,
  }) async {
    if (throwsOnRegister) {
      throw Exception('unavailable');
    }

    this.regions = regions;
  }

  @override
  Future<void> unregisterChecklist(String checklistId) async {
    regions = [
      for (final region in regions)
        if (region.checklistId != checklistId) region,
    ];
  }
}
