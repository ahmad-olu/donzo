import 'package:donezo/reminders/application/providers/reminder_notification_provider.dart';
import 'package:donezo/reminders/application/services/geofence_reminder_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'geofence_reminder_provider.g.dart';

@riverpod
GeofenceReminderClient geofenceReminderClient(Ref ref) {
  return GeofencingApiReminderClient();
}

@riverpod
GeofenceReminderService geofenceReminderService(Ref ref) {
  return GeofenceReminderService(
    client: ref.watch(geofenceReminderClientProvider),
    notificationService: ref.watch(reminderNotificationServiceProvider),
  );
}
