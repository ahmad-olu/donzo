import 'package:donezo/reminders/application/services/location_reminder_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'location_reminder_provider.g.dart';

@riverpod
LocationReminderClient locationReminderClient(Ref ref) {
  return GeolocatorLocationReminderClient();
}

@riverpod
LocationReminderService locationReminderService(Ref ref) {
  return LocationReminderService(ref.watch(locationReminderClientProvider));
}
