import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/reminders/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReminderNotificationService', () {
    test('initializes the client once', () async {
      final client = _FakeReminderNotificationClient();
      final service = ReminderNotificationService(client);

      await service.initialize();
      await service.initialize();

      expect(client.initializeCount, 1);
    });

    test(
      'requests permission only when scheduling a future reminder',
      () async {
        final client = _FakeReminderNotificationClient();
        final service = ReminderNotificationService(client);
        final scheduledAt = DateTime.now().add(const Duration(minutes: 5));

        final scheduled = await service.scheduleBasicChecklistReminder(
          id: 7,
          checklistId: 'checklist-id',
          checklistTitle: 'Pack bag',
          scheduledAt: scheduledAt,
        );

        expect(scheduled, isTrue);
        expect(client.permissionRequestCount, 1);
        expect(client.scheduledRequests.single.id, 7);
        expect(client.scheduledRequests.single.title, 'Donezo reminder');
        expect(client.scheduledRequests.single.body, 'Check Pack bag.');
        expect(
          client.scheduledRequests.single.payload,
          'checklist:checklist-id',
        );
        expect(
          client.scheduledRequests.single.repeat,
          ReminderNotificationRepeat.none,
        );
      },
    );

    test('does not schedule when permission is denied', () async {
      final client = _FakeReminderNotificationClient(permissionsGranted: false);
      final service = ReminderNotificationService(client);

      final scheduled = await service.scheduleBasicChecklistReminder(
        id: 7,
        checklistId: 'checklist-id',
        checklistTitle: 'Pack bag',
        scheduledAt: DateTime.now().add(const Duration(minutes: 5)),
      );

      expect(scheduled, isFalse);
      expect(client.permissionRequestCount, 1);
      expect(client.scheduledRequests, isEmpty);
    });

    test('does not schedule reminders in the past', () async {
      final client = _FakeReminderNotificationClient();
      final service = ReminderNotificationService(client);

      final scheduled = await service.scheduleBasicChecklistReminder(
        id: 7,
        checklistId: 'checklist-id',
        checklistTitle: 'Pack bag',
        scheduledAt: DateTime.now().subtract(const Duration(minutes: 1)),
      );

      expect(scheduled, isFalse);
      expect(client.permissionRequestCount, 0);
      expect(client.scheduledRequests, isEmpty);
    });

    test('cancels reminders through the client', () async {
      final client = _FakeReminderNotificationClient();
      final service = ReminderNotificationService(client);

      await service.cancelReminder(7);

      expect(client.cancelledIds, [7]);
    });

    test(
      'schedules daily checklist reminders at the next local time',
      () async {
        final client = _FakeReminderNotificationClient();
        final service = ReminderNotificationService(client);

        final scheduled = await service.scheduleChecklistTimeReminders(
          checklistId: 'checklist-id',
          checklistTitle: 'Pack bag',
          triggers: [
            ReminderTrigger.time(hour: 9, minute: 30),
          ],
          now: DateTime(2026, 7, 14, 8),
        );

        expect(scheduled, isTrue);
        expect(client.permissionRequestCount, 1);
        expect(client.scheduledRequests, hasLength(1));
        expect(
          client.scheduledRequests.single.id,
          ReminderNotificationService.notificationIdForChecklistReminder(
            'checklist-id',
            0,
          ),
        );
        expect(
          client.scheduledRequests.single.scheduledAt,
          DateTime(2026, 7, 14, 9, 30),
        );
        expect(
          client.scheduledRequests.single.repeat,
          ReminderNotificationRepeat.daily,
        );
      },
    );

    test(
      'moves daily checklist reminders to tomorrow after the time passes',
      () async {
        final client = _FakeReminderNotificationClient();
        final service = ReminderNotificationService(client);

        await service.scheduleChecklistTimeReminders(
          checklistId: 'checklist-id',
          checklistTitle: 'Pack bag',
          triggers: [
            ReminderTrigger.time(hour: 9, minute: 30),
          ],
          now: DateTime(2026, 7, 14, 10),
        );

        expect(
          client.scheduledRequests.single.scheduledAt,
          DateTime(2026, 7, 15, 9, 30),
        );
      },
    );

    test('schedules selected weekdays as weekly checklist reminders', () async {
      final client = _FakeReminderNotificationClient();
      final service = ReminderNotificationService(client);

      await service.scheduleChecklistTimeReminders(
        checklistId: 'checklist-id',
        checklistTitle: 'Pack bag',
        triggers: [
          ReminderTrigger.time(
            hour: 9,
            minute: 30,
            weekdays: const [DateTime.monday, DateTime.wednesday],
          ),
        ],
        now: DateTime(2026, 7, 14, 10),
      );

      expect(client.scheduledRequests, hasLength(2));
      expect(
        client.scheduledRequests.map((request) => request.scheduledAt),
        [
          DateTime(2026, 7, 20, 9, 30),
          DateTime(2026, 7, 15, 9, 30),
        ],
      );
      expect(
        client.scheduledRequests.map((request) => request.repeat),
        everyElement(ReminderNotificationRepeat.weekly),
      );
    });

    test('cancels existing checklist slots before rescheduling', () async {
      final client = _FakeReminderNotificationClient();
      final service = ReminderNotificationService(client);

      await service.scheduleChecklistTimeReminders(
        checklistId: 'checklist-id',
        checklistTitle: 'Pack bag',
        triggers: [
          ReminderTrigger.time(hour: 9, minute: 30),
        ],
        now: DateTime(2026, 7, 14, 8),
      );

      expect(
        client.cancelledIds.take(2),
        [
          ReminderNotificationService.notificationIdForChecklistReminder(
            'checklist-id',
            0,
          ),
          ReminderNotificationService.notificationIdForChecklistReminder(
            'checklist-id',
            1,
          ),
        ],
      );
    });

    test('parses checklist IDs from notification payloads', () {
      expect(
        ReminderNotificationService.payloadForChecklist('checklist-id'),
        'checklist:checklist-id',
      );
      expect(
        ReminderNotificationService.checklistIdFromPayload(
          'checklist:checklist-id',
        ),
        'checklist-id',
      );
      expect(
        ReminderNotificationService.checklistIdFromPayload('unknown'),
        isNull,
      );
    });
  });
}

class _FakeReminderNotificationClient implements ReminderNotificationClient {
  _FakeReminderNotificationClient({this.permissionsGranted = true});

  final bool permissionsGranted;
  final scheduledRequests = <ReminderNotificationRequest>[];
  final cancelledIds = <int>[];
  int initializeCount = 0;
  int permissionRequestCount = 0;

  @override
  Future<void> initialize({
    required ReminderNotificationTapHandler? onTap,
  }) async {
    initializeCount++;
  }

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
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }
}
