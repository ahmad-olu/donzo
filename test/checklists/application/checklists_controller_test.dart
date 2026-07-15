import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/history/history.dart';
import 'package:donezo/reminders/reminders.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_checklist_repository.dart';
import '../../helpers/fake_history_repository.dart';

void main() {
  group('ChecklistsController', () {
    test('does not create a checklist with empty parsed items', () async {
      final repository = FakeChecklistRepository();
      final container = ProviderContainer(
        overrides: [
          checklistRepositoryProvider.overrideWith((ref) => repository),
          historyRepositoryProvider.overrideWith(
            (ref) => FakeHistoryRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(checklistsControllerProvider.future);

      await container
          .read(checklistsControllerProvider.notifier)
          .createChecklist(title: 'Empty', rawItemsText: ' \n\n ');

      expect(repository.savedChecklists, isEmpty);
    });

    test('does not create a checklist with too many parsed items', () async {
      final repository = FakeChecklistRepository();
      final container = ProviderContainer(
        overrides: [
          checklistRepositoryProvider.overrideWith((ref) => repository),
          historyRepositoryProvider.overrideWith(
            (ref) => FakeHistoryRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(checklistsControllerProvider.future);

      await container
          .read(checklistsControllerProvider.notifier)
          .createChecklist(
            title: 'Too large',
            rawItemsText: _oversizedRawItemsText(),
          );

      expect(repository.savedChecklists, isEmpty);
    });

    test(
      'does not overwrite an existing checklist with empty parsed items',
      () async {
        final now = DateTime(2026, 7, 14);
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
        final container = ProviderContainer(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(checklistsControllerProvider.future);

        await container
            .read(checklistsControllerProvider.notifier)
            .updateChecklist(
              checklistId: 'checklist-id',
              title: 'Empty',
              rawItemsText: ' \n\n ',
              resetPolicy: const ResetPolicy.daily(),
              reminderTriggers: const [],
            );

        final checklist = repository.savedChecklists.single;
        expect(checklist.title, 'Pack bag');
        expect(checklist.rawItemsText, 'Laptop\nCharger');
        expect(checklist.items, hasLength(2));
        expect(checklist.resetPolicy.type, ResetPolicyType.manual);
      },
    );

    test(
      'does not overwrite an existing checklist with too many parsed items',
      () async {
        final now = DateTime(2026, 7, 14);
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
        final container = ProviderContainer(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(checklistsControllerProvider.future);

        await container
            .read(checklistsControllerProvider.notifier)
            .updateChecklist(
              checklistId: 'checklist-id',
              title: 'Too large',
              rawItemsText: _oversizedRawItemsText(),
              resetPolicy: const ResetPolicy.daily(),
              reminderTriggers: const [],
            );

        final checklist = repository.savedChecklists.single;
        expect(checklist.title, 'Pack bag');
        expect(checklist.rawItemsText, 'Laptop\nCharger');
        expect(checklist.items, hasLength(2));
        expect(checklist.resetPolicy.type, ResetPolicyType.manual);
      },
    );

    test(
      'schedules reminders when creating a checklist with a time trigger',
      () async {
        final repository = FakeChecklistRepository();
        final reminderClient = _FakeReminderNotificationClient();
        final container = ProviderContainer(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
            reminderNotificationClientProvider.overrideWith(
              (ref) => reminderClient,
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(checklistsControllerProvider.future);

        await container
            .read(checklistsControllerProvider.notifier)
            .createChecklist(
              title: 'Pack bag',
              rawItemsText: 'Laptop',
              reminderTriggers: [
                ReminderTrigger.time(hour: 9, minute: 30),
              ],
            );

        expect(reminderClient.permissionRequestCount, 1);
        expect(reminderClient.scheduledRequests, hasLength(1));
        expect(
          reminderClient.scheduledRequests.single.payload,
          'checklist:${repository.savedChecklists.single.id}',
        );
        expect(
          reminderClient.scheduledRequests.single.repeat,
          ReminderNotificationRepeat.daily,
        );
      },
    );

    test(
      'cancels old reminders when a checklist reminder is removed',
      () async {
        final now = DateTime(2026, 7, 14);
        final repository = FakeChecklistRepository(
          initialChecklists: [
            Checklist(
              id: 'checklist-id',
              title: 'Pack bag',
              rawItemsText: 'Laptop',
              createdAt: now,
              updatedAt: now,
              reminderTriggers: [
                ReminderTrigger.time(hour: 9, minute: 30),
              ],
              items: const [
                ChecklistItem(id: 'item-1', text: 'Laptop'),
              ],
            ),
          ],
        );
        final reminderClient = _FakeReminderNotificationClient();
        final container = ProviderContainer(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
            reminderNotificationClientProvider.overrideWith(
              (ref) => reminderClient,
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(checklistsControllerProvider.future);

        await container
            .read(checklistsControllerProvider.notifier)
            .updateChecklist(
              checklistId: 'checklist-id',
              title: 'Pack bag',
              rawItemsText: 'Laptop',
              resetPolicy: const ResetPolicy.manual(),
              reminderTriggers: const [],
            );

        expect(reminderClient.scheduledRequests, isEmpty);
        expect(
          reminderClient.cancelledIds,
          contains(
            ReminderNotificationService.notificationIdForChecklistReminder(
              'checklist-id',
              0,
            ),
          ),
        );
      },
    );

    test(
      'registers geofences when creating a checklist with a location trigger',
      () async {
        final repository = FakeChecklistRepository();
        final geofenceClient = _FakeGeofenceReminderClient();
        final container = ProviderContainer(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
            geofenceReminderClientProvider.overrideWith(
              (ref) => geofenceClient,
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(checklistsControllerProvider.future);

        final outcome = await container
            .read(checklistsControllerProvider.notifier)
            .createChecklist(
              title: 'Errand',
              rawItemsText: 'Buy milk',
              reminderTriggers: [
                ReminderTrigger.location(
                  latitude: 6.5244,
                  longitude: 3.3792,
                  radiusMeters: 150,
                  event: LocationTriggerEvent.enter,
                ),
              ],
            );

        expect(outcome, ChecklistSaveOutcome.saved);
        expect(geofenceClient.regions, hasLength(1));
        expect(
          geofenceClient.regions.single.checklistId,
          repository.savedChecklists.single.id,
        );
      },
    );

    test('returns geofence fallback when registration fails', () async {
      final repository = FakeChecklistRepository();
      final geofenceClient = _FakeGeofenceReminderClient(
        throwsOnRegister: true,
      );
      final container = ProviderContainer(
        overrides: [
          checklistRepositoryProvider.overrideWith((ref) => repository),
          historyRepositoryProvider.overrideWith(
            (ref) => FakeHistoryRepository(),
          ),
          geofenceReminderClientProvider.overrideWith(
            (ref) => geofenceClient,
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(checklistsControllerProvider.future);

      final outcome = await container
          .read(checklistsControllerProvider.notifier)
          .createChecklist(
            title: 'Errand',
            rawItemsText: 'Buy milk',
            reminderTriggers: [
              ReminderTrigger.location(
                latitude: 6.5244,
                longitude: 3.3792,
                radiusMeters: 150,
                event: LocationTriggerEvent.enter,
              ),
            ],
          );

      expect(outcome, ChecklistSaveOutcome.savedWithGeofenceUnavailable);
      expect(repository.savedChecklists, hasLength(1));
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
  final scheduledRequests = <ReminderNotificationRequest>[];
  final cancelledIds = <int>[];
  int permissionRequestCount = 0;

  @override
  Future<void> initialize({
    required ReminderNotificationTapHandler? onTap,
  }) async {}

  @override
  Future<bool> requestPermissions() async {
    permissionRequestCount++;
    return true;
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
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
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
