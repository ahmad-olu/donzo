import 'package:equatable/equatable.dart';

enum ReminderTriggerType {
  manual,
  time,
  location,
}

enum LocationTriggerEvent {
  enter,
  exit,
}

class ReminderTrigger extends Equatable {
  const ReminderTrigger._({
    required this.type,
    this.hour,
    this.minute,
    this.weekdays = const [],
    this.latitude,
    this.longitude,
    this.radiusMeters,
    this.locationEvent,
    this.locationLabel,
  });

  const ReminderTrigger.manual() : this._(type: ReminderTriggerType.manual);

  factory ReminderTrigger.time({
    required int hour,
    required int minute,
    List<int> weekdays = const [],
  }) {
    assert(hour >= 0 && hour <= 23, 'Hour must be from 0 to 23.');
    assert(minute >= 0 && minute <= 59, 'Minute must be from 0 to 59.');
    assert(
      weekdays.length <= 7,
      'A time reminder can target at most seven weekdays.',
    );

    return ReminderTrigger._(
      type: ReminderTriggerType.time,
      hour: hour,
      minute: minute,
      weekdays: weekdays,
    );
  }

  factory ReminderTrigger.location({
    required double latitude,
    required double longitude,
    required double radiusMeters,
    required LocationTriggerEvent event,
    String? label,
  }) {
    assert(
      radiusMeters > 0,
      'Location reminder radius must be greater than zero.',
    );

    return ReminderTrigger._(
      type: ReminderTriggerType.location,
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
      locationEvent: event,
      locationLabel: label,
    );
  }

  final ReminderTriggerType type;
  final int? hour;
  final int? minute;
  final List<int> weekdays;
  final double? latitude;
  final double? longitude;
  final double? radiusMeters;
  final LocationTriggerEvent? locationEvent;
  final String? locationLabel;

  @override
  List<Object?> get props => [
    type,
    hour,
    minute,
    ...weekdays,
    latitude,
    longitude,
    radiusMeters,
    locationEvent,
    locationLabel,
  ];
}
