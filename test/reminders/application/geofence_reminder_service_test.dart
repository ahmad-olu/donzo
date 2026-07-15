import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/reminders/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeofenceReminderService', () {
    test('registers location triggers as geofence regions', () async {
      final client = _FakeGeofenceReminderClient();
      final notificationClient = _FakeReminderNotificationClient();
      final service = GeofenceReminderService(
        client: client,
        notificationService: ReminderNotificationService(notificationClient),
      );

      final status = await service.registerChecklistGeofences(
        checklistId: 'checklist-id',
        checklistTitle: 'Errand',
        triggers: [
          ReminderTrigger.location(
            latitude: 6.5244,
            longitude: 3.3792,
            radiusMeters: 150,
            event: LocationTriggerEvent.enter,
          ),
        ],
      );

      expect(status, GeofenceRegistrationStatus.registered);
      expect(client.regions, hasLength(1));
      expect(client.regions.single.id, 'checklist:checklist-id:location:0');
      expect(client.regions.single.checklistTitle, 'Errand');
      expect(client.regions.single.radiusMeters, 150);
    });

    test('returns noRegions when no location triggers exist', () async {
      final client = _FakeGeofenceReminderClient();
      final notificationClient = _FakeReminderNotificationClient();
      final service = GeofenceReminderService(
        client: client,
        notificationService: ReminderNotificationService(notificationClient),
      );

      final status = await service.registerChecklistGeofences(
        checklistId: 'checklist-id',
        checklistTitle: 'Errand',
        triggers: [
          ReminderTrigger.time(hour: 9, minute: 30),
        ],
      );

      expect(status, GeofenceRegistrationStatus.noRegions);
      expect(client.regions, isEmpty);
    });

    test('returns unavailable when registration throws', () async {
      final client = _FakeGeofenceReminderClient(throwsOnRegister: true);
      final notificationClient = _FakeReminderNotificationClient();
      final service = GeofenceReminderService(
        client: client,
        notificationService: ReminderNotificationService(notificationClient),
      );

      final status = await service.registerChecklistGeofences(
        checklistId: 'checklist-id',
        checklistTitle: 'Errand',
        triggers: [
          ReminderTrigger.location(
            latitude: 6.5244,
            longitude: 3.3792,
            radiusMeters: 150,
            event: LocationTriggerEvent.enter,
          ),
        ],
      );

      expect(status, GeofenceRegistrationStatus.unavailable);
    });

    test(
      'shows a checklist notification when a matching geofence fires',
      () async {
        final client = _FakeGeofenceReminderClient();
        final notificationClient = _FakeReminderNotificationClient();
        final service = GeofenceReminderService(
          client: client,
          notificationService: ReminderNotificationService(notificationClient),
        );
        await service.registerChecklistGeofences(
          checklistId: 'checklist-id',
          checklistTitle: 'Errand',
          triggers: [
            ReminderTrigger.location(
              latitude: 6.5244,
              longitude: 3.3792,
              radiusMeters: 150,
              event: LocationTriggerEvent.enter,
            ),
          ],
        );

        await client.fire(client.regions.single);

        expect(notificationClient.permissionRequestCount, 1);
        expect(notificationClient.shownPayloads, ['checklist:checklist-id']);
      },
    );
  });
}

class _FakeGeofenceReminderClient implements GeofenceReminderClient {
  _FakeGeofenceReminderClient({this.throwsOnRegister = false});

  final bool throwsOnRegister;
  List<GeofenceReminderRegion> regions = [];
  GeofenceReminderTriggerHandler? _onTriggered;

  @override
  Future<void> registerRegions({
    required List<GeofenceReminderRegion> regions,
    required GeofenceReminderTriggerHandler onTriggered,
  }) async {
    if (throwsOnRegister) {
      throw Exception('unavailable');
    }

    this.regions = regions;
    _onTriggered = onTriggered;
  }

  @override
  Future<void> unregisterChecklist(String checklistId) async {
    regions = [
      for (final region in regions)
        if (region.checklistId != checklistId) region,
    ];
  }

  Future<void> fire(GeofenceReminderRegion region) async {
    await _onTriggered?.call(region);
  }
}

class _FakeReminderNotificationClient implements ReminderNotificationClient {
  final shownPayloads = <String>[];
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
  }) async {}

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    shownPayloads.add(payload);
  }

  @override
  Future<void> cancel(int id) async {}
}
