import 'dart:async';

import 'package:donezo/checklists/domain/models/reminder_trigger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

typedef ReminderNotificationTapHandler = void Function(String payload);

enum ReminderNotificationRepeat {
  none,
  daily,
  weekly,
}

abstract interface class ReminderNotificationClient {
  Future<void> initialize({
    required ReminderNotificationTapHandler? onTap,
  });

  Future<bool> requestPermissions();

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime scheduledAt,
    required ReminderNotificationRepeat repeat,
  });

  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  });

  Future<void> cancel(int id);
}

class FlutterReminderNotificationClient implements ReminderNotificationClient {
  FlutterReminderNotificationClient({
    FlutterLocalNotificationsPlugin? notifications,
  }) : _notifications = notifications ?? FlutterLocalNotificationsPlugin();

  static const channelId = 'donezo_checklist_reminders';
  static const channelName = 'Checklist reminders';
  static const channelDescription = 'Reminders for Donezo checklists.';

  final FlutterLocalNotificationsPlugin _notifications;
  bool _isInitialized = false;

  @override
  Future<void> initialize({
    required ReminderNotificationTapHandler? onTap,
  }) async {
    if (_isInitialized) {
      return;
    }

    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));

    const androidSettings = AndroidInitializationSettings('ic_notification');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open Donezo',
    );
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
    );

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          onTap?.call(payload);
        }
      },
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);

    _isInitialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    final androidGranted = await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    if (androidGranted != null) {
      return androidGranted;
    }

    final iosGranted = await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    if (iosGranted != null) {
      return iosGranted;
    }

    final macosGranted = await _notifications
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    return macosGranted ?? true;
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
    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledAt, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: switch (repeat) {
        ReminderNotificationRepeat.none => null,
        ReminderNotificationRepeat.daily => DateTimeComponents.time,
        ReminderNotificationRepeat.weekly =>
          DateTimeComponents.dayOfWeekAndTime,
      },
      payload: payload,
    );
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    await _notifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _notifications.cancel(id: id);
  }

  static const _androidChannel = AndroidNotificationChannel(
    channelId,
    channelName,
    description: channelDescription,
  );
}

class ReminderNotificationService {
  ReminderNotificationService(this._client);

  static const payloadPrefix = 'checklist:';
  static const maxScheduledReminderSlotsPerChecklist = 32;

  final ReminderNotificationClient _client;
  ReminderNotificationTapHandler? _onTap;
  bool _isInitialized = false;

  Future<void> initialize({
    ReminderNotificationTapHandler? onTap,
  }) async {
    _onTap = onTap ?? _onTap;
    if (_isInitialized) {
      return;
    }

    await _client.initialize(onTap: _handleTap);
    _isInitialized = true;
  }

  Future<bool> scheduleBasicChecklistReminder({
    required int id,
    required String checklistId,
    required String checklistTitle,
    required DateTime scheduledAt,
  }) async {
    await initialize();

    if (!scheduledAt.isAfter(DateTime.now())) {
      return false;
    }

    final granted = await _client.requestPermissions();
    if (!granted) {
      return false;
    }

    await _client.schedule(
      id: id,
      title: 'Donezo reminder',
      body: 'Check $checklistTitle.',
      payload: payloadForChecklist(checklistId),
      scheduledAt: scheduledAt,
      repeat: ReminderNotificationRepeat.none,
    );
    return true;
  }

  Future<bool> scheduleChecklistTimeReminders({
    required String checklistId,
    required String checklistTitle,
    required List<ReminderTrigger> triggers,
    DateTime? now,
  }) async {
    final timeTriggers = triggers
        .where((trigger) => trigger.type == ReminderTriggerType.time)
        .toList(growable: false);
    if (timeTriggers.isEmpty) {
      return true;
    }

    await initialize();

    final granted = await _client.requestPermissions();
    if (!granted) {
      return false;
    }

    await cancelChecklistReminders(checklistId);

    final currentTime = now ?? DateTime.now();
    var slot = 0;
    for (final trigger in timeTriggers) {
      final hour = trigger.hour;
      final minute = trigger.minute;
      if (hour == null || minute == null) {
        continue;
      }

      final weekdays = _normalizedWeekdays(trigger.weekdays);
      if (weekdays.isEmpty) {
        await _scheduleChecklistReminderSlot(
          checklistId: checklistId,
          checklistTitle: checklistTitle,
          scheduledAt: _nextDailyOccurrence(
            hour: hour,
            minute: minute,
            now: currentTime,
          ),
          repeat: ReminderNotificationRepeat.daily,
          slot: slot,
        );
        slot++;
      } else {
        for (final weekday in weekdays) {
          if (slot >= maxScheduledReminderSlotsPerChecklist) {
            return true;
          }

          await _scheduleChecklistReminderSlot(
            checklistId: checklistId,
            checklistTitle: checklistTitle,
            scheduledAt: _nextWeekdayOccurrence(
              weekday: weekday,
              hour: hour,
              minute: minute,
              now: currentTime,
            ),
            repeat: ReminderNotificationRepeat.weekly,
            slot: slot,
          );
          slot++;
        }
      }

      if (slot >= maxScheduledReminderSlotsPerChecklist) {
        return true;
      }
    }

    return true;
  }

  Future<void> cancelReminder(int id) async {
    await initialize();
    await _client.cancel(id);
  }

  Future<void> cancelChecklistReminders(String checklistId) async {
    await initialize();
    for (var slot = 0; slot < maxScheduledReminderSlotsPerChecklist; slot++) {
      await _client.cancel(
        notificationIdForChecklistReminder(checklistId, slot),
      );
    }
  }

  Future<bool> showChecklistGeofenceReminder({
    required String checklistId,
    required String checklistTitle,
    required int slot,
  }) async {
    await initialize();

    final granted = await _client.requestPermissions();
    if (!granted) {
      return false;
    }

    await _client.show(
      id: notificationIdForChecklistReminder(
        checklistId,
        maxScheduledReminderSlotsPerChecklist + slot,
      ),
      title: 'Donezo reminder',
      body: 'Check $checklistTitle.',
      payload: payloadForChecklist(checklistId),
    );
    return true;
  }

  static String payloadForChecklist(String checklistId) {
    return '$payloadPrefix$checklistId';
  }

  static String? checklistIdFromPayload(String payload) {
    if (!payload.startsWith(payloadPrefix)) {
      return null;
    }

    final checklistId = payload.substring(payloadPrefix.length);
    return checklistId.isEmpty ? null : checklistId;
  }

  @visibleForTesting
  static int notificationIdForChecklistReminder(String checklistId, int slot) {
    final hash = checklistId.codeUnits.fold<int>(
      0,
      (value, codeUnit) => (value * 31 + codeUnit) & 0x3fffffff,
    );
    return 100000 + ((hash + slot) % 2000000000);
  }

  Future<void> _scheduleChecklistReminderSlot({
    required String checklistId,
    required String checklistTitle,
    required DateTime scheduledAt,
    required ReminderNotificationRepeat repeat,
    required int slot,
  }) async {
    await _client.schedule(
      id: notificationIdForChecklistReminder(checklistId, slot),
      title: 'Donezo reminder',
      body: 'Check $checklistTitle.',
      payload: payloadForChecklist(checklistId),
      scheduledAt: scheduledAt,
      repeat: repeat,
    );
  }

  static DateTime _nextDailyOccurrence({
    required int hour,
    required int minute,
    required DateTime now,
  }) {
    final candidate = DateTime(now.year, now.month, now.day, hour, minute);
    return candidate.isAfter(now)
        ? candidate
        : candidate.add(const Duration(days: 1));
  }

  static DateTime _nextWeekdayOccurrence({
    required int weekday,
    required int hour,
    required int minute,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day, hour, minute);
    final daysUntil = (weekday - today.weekday) % DateTime.daysPerWeek;
    final candidate = today.add(Duration(days: daysUntil));
    return candidate.isAfter(now)
        ? candidate
        : candidate.add(const Duration(days: DateTime.daysPerWeek));
  }

  static List<int> _normalizedWeekdays(List<int> weekdays) {
    final normalized =
        weekdays
            .where(
              (weekday) =>
                  weekday >= DateTime.monday && weekday <= DateTime.sunday,
            )
            .toSet()
            .toList()
          ..sort();
    return normalized;
  }

  void _handleTap(String payload) {
    _onTap?.call(payload);
  }
}

@visibleForTesting
class ReminderNotificationRequest {
  const ReminderNotificationRequest({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
    required this.scheduledAt,
    required this.repeat,
  });

  final int id;
  final String title;
  final String body;
  final String payload;
  final DateTime scheduledAt;
  final ReminderNotificationRepeat repeat;
}
