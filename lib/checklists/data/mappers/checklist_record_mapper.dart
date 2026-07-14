import 'package:donezo/checklists/domain/domain.dart';

class ChecklistRecordMapper {
  const ChecklistRecordMapper._();

  static Map<String, Object?> toMap(Checklist checklist) {
    return {
      'id': checklist.id,
      'title': checklist.title,
      'rawItemsText': checklist.rawItemsText,
      'items': checklist.items.map(_itemToMap).toList(growable: false),
      'resetPolicy': _resetPolicyToMap(checklist.resetPolicy),
      'reminderTriggers': checklist.reminderTriggers
          .map(_reminderTriggerToMap)
          .toList(growable: false),
      'createdAt': checklist.createdAt.toIso8601String(),
      'updatedAt': checklist.updatedAt.toIso8601String(),
      'lastResetAt': checklist.lastResetAt?.toIso8601String(),
      'lastCompletedAt': checklist.lastCompletedAt?.toIso8601String(),
    };
  }

  static Checklist fromHiveMap(Map<dynamic, dynamic> map) {
    return fromMap(Map<String, Object?>.from(map));
  }

  static Checklist fromMap(Map<String, Object?> map) {
    return Checklist(
      id: map['id']! as String,
      title: map['title']! as String,
      rawItemsText: map['rawItemsText']! as String,
      items: _readList(map['items']).map(_itemFromMap).toList(growable: false),
      resetPolicy: _resetPolicyFromMap(_readMap(map['resetPolicy'])),
      reminderTriggers: _readList(map['reminderTriggers'])
          .map((value) => _reminderTriggerFromMap(_readMap(value)))
          .toList(growable: false),
      createdAt: DateTime.parse(map['createdAt']! as String),
      updatedAt: DateTime.parse(map['updatedAt']! as String),
      lastResetAt: _optionalDateTime(map['lastResetAt']),
      lastCompletedAt: _optionalDateTime(map['lastCompletedAt']),
    );
  }

  static Map<String, Object?> _itemToMap(ChecklistItem item) {
    return {
      'id': item.id,
      'text': item.text,
      'isChecked': item.isChecked,
    };
  }

  static ChecklistItem _itemFromMap(Object? value) {
    final map = _readMap(value);
    return ChecklistItem(
      id: map['id']! as String,
      text: map['text']! as String,
      isChecked: map['isChecked']! as bool,
    );
  }

  static Map<String, Object?> _resetPolicyToMap(ResetPolicy policy) {
    return {
      'type': policy.type.name,
      'intervalMicroseconds': policy.interval?.inMicroseconds,
    };
  }

  static ResetPolicy _resetPolicyFromMap(Map<String, Object?> map) {
    final type = ResetPolicyType.values.byName(map['type']! as String);
    return switch (type) {
      ResetPolicyType.manual => const ResetPolicy.manual(),
      ResetPolicyType.onClose => const ResetPolicy.onClose(),
      ResetPolicyType.daily => const ResetPolicy.daily(),
      ResetPolicyType.weekly => const ResetPolicy.weekly(),
      ResetPolicyType.custom => ResetPolicy.custom(
        Duration(microseconds: map['intervalMicroseconds']! as int),
      ),
    };
  }

  static Map<String, Object?> _reminderTriggerToMap(ReminderTrigger trigger) {
    return {
      'type': trigger.type.name,
      'hour': trigger.hour,
      'minute': trigger.minute,
      'weekdays': trigger.weekdays,
      'latitude': trigger.latitude,
      'longitude': trigger.longitude,
      'radiusMeters': trigger.radiusMeters,
      'locationEvent': trigger.locationEvent?.name,
      'locationLabel': trigger.locationLabel,
    };
  }

  static ReminderTrigger _reminderTriggerFromMap(Map<String, Object?> map) {
    final type = ReminderTriggerType.values.byName(map['type']! as String);
    return switch (type) {
      ReminderTriggerType.manual => const ReminderTrigger.manual(),
      ReminderTriggerType.time => ReminderTrigger.time(
        hour: map['hour']! as int,
        minute: map['minute']! as int,
        weekdays: _readList(map['weekdays']).cast<int>(),
      ),
      ReminderTriggerType.location => ReminderTrigger.location(
        latitude: map['latitude']! as double,
        longitude: map['longitude']! as double,
        radiusMeters: map['radiusMeters']! as double,
        event: LocationTriggerEvent.values.byName(
          map['locationEvent']! as String,
        ),
        label: map['locationLabel'] as String?,
      ),
    };
  }

  static List<Object?> _readList(Object? value) {
    return (value! as List).cast<Object?>();
  }

  static Map<String, Object?> _readMap(Object? value) {
    return Map<String, Object?>.from(value! as Map);
  }

  static DateTime? _optionalDateTime(Object? value) {
    if (value == null) {
      return null;
    }

    return DateTime.parse(value as String);
  }
}
