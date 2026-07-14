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
  }) async {
    scheduledRequests.add(
      ReminderNotificationRequest(
        id: id,
        title: title,
        body: body,
        payload: payload,
        scheduledAt: scheduledAt,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }
}
