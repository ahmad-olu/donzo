import 'package:donezo/reminders/application/services/reminder_notification_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_notification_provider.g.dart';

@riverpod
ReminderNotificationClient reminderNotificationClient(Ref ref) {
  return FlutterReminderNotificationClient();
}

@riverpod
ReminderNotificationService reminderNotificationService(Ref ref) {
  return ReminderNotificationService(
    ref.watch(reminderNotificationClientProvider),
  );
}
