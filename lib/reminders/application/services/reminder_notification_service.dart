import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

typedef ReminderNotificationTapHandler = void Function(String payload);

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
    );
    return true;
  }

  Future<void> cancelReminder(int id) async {
    await initialize();
    await _client.cancel(id);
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
  });

  final int id;
  final String title;
  final String body;
  final String payload;
  final DateTime scheduledAt;
}
