import 'package:donezo/checklists/domain/models/reminder_trigger.dart';
import 'package:donezo/reminders/application/services/reminder_notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:geofencing_api/geofencing_api.dart' as geofencing;

enum GeofenceRegistrationStatus {
  noRegions,
  registered,
  unavailable,
}

typedef GeofenceReminderTriggerHandler =
    Future<void> Function(
      GeofenceReminderRegion region,
    );

class GeofenceReminderRegion {
  const GeofenceReminderRegion({
    required this.id,
    required this.checklistId,
    required this.checklistTitle,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.event,
    required this.slot,
  });

  final String id;
  final String checklistId;
  final String checklistTitle;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final LocationTriggerEvent event;
  final int slot;
}

abstract interface class GeofenceReminderClient {
  Future<void> registerRegions({
    required List<GeofenceReminderRegion> regions,
    required GeofenceReminderTriggerHandler onTriggered,
  });

  Future<void> unregisterChecklist(String checklistId);
}

class GeofencingApiReminderClient implements GeofenceReminderClient {
  GeofencingApiReminderClient({geofencing.Geofencing? geofencingInstance})
    : _geofencing = geofencingInstance ?? geofencing.Geofencing.instance;

  final geofencing.Geofencing _geofencing;
  final _regionsById = <String, GeofenceReminderRegion>{};
  GeofenceReminderTriggerHandler? _onTriggered;
  bool _isListening = false;

  @override
  Future<void> registerRegions({
    required List<GeofenceReminderRegion> regions,
    required GeofenceReminderTriggerHandler onTriggered,
  }) async {
    _onTriggered = onTriggered;
    if (!_isListening) {
      _geofencing.addGeofenceStatusChangedListener(_handleStatusChanged);
      _isListening = true;
    }

    final checklistIds = regions.map((region) => region.checklistId).toSet();
    _regionsById.removeWhere(
      (_, region) => checklistIds.contains(region.checklistId),
    );
    for (final region in regions) {
      _regionsById[region.id] = region;
    }

    await _restart();
  }

  @override
  Future<void> unregisterChecklist(String checklistId) async {
    _regionsById.removeWhere((_, region) => region.checklistId == checklistId);
    await _restart();
  }

  Future<void> _restart() async {
    if (_geofencing.isRunningService) {
      await _geofencing.stop();
    }

    if (_regionsById.isEmpty) {
      return;
    }

    _geofencing.setup(
      interval: 10000,
      statusChangeDelay: 10000,
      printsDebugLog: kDebugMode,
    );
    await _geofencing.start(
      regions: _regionsById.values.map(_toGeofenceRegion).toSet(),
    );
  }

  Future<void> _handleStatusChanged(
    geofencing.GeofenceRegion geofenceRegion,
    geofencing.GeofenceStatus geofenceStatus,
    geofencing.Location location,
  ) async {
    final region = _regionsById[geofenceRegion.id];
    if (region == null) {
      return;
    }

    final expectedStatus = switch (region.event) {
      LocationTriggerEvent.enter => geofencing.GeofenceStatus.enter,
      LocationTriggerEvent.exit => geofencing.GeofenceStatus.exit,
    };
    if (geofenceStatus != expectedStatus) {
      return;
    }

    await _onTriggered?.call(region);
  }

  geofencing.GeofenceRegion _toGeofenceRegion(GeofenceReminderRegion region) {
    return geofencing.GeofenceRegion.circular(
      id: region.id,
      data: region.checklistId,
      center: geofencing.LatLng(region.latitude, region.longitude),
      radius: region.radiusMeters < 10 ? 10 : region.radiusMeters,
    );
  }
}

class GeofenceReminderService {
  GeofenceReminderService({
    required this.client,
    required this.notificationService,
  });

  final GeofenceReminderClient client;
  final ReminderNotificationService notificationService;

  Future<GeofenceRegistrationStatus> registerChecklistGeofences({
    required String checklistId,
    required String checklistTitle,
    required List<ReminderTrigger> triggers,
  }) async {
    final regions = _regionsFor(
      checklistId: checklistId,
      checklistTitle: checklistTitle,
      triggers: triggers,
    );
    if (regions.isEmpty) {
      return GeofenceRegistrationStatus.noRegions;
    }

    try {
      await client.registerRegions(
        regions: regions,
        onTriggered: _showNotification,
      );
      return GeofenceRegistrationStatus.registered;
    } on Exception {
      return GeofenceRegistrationStatus.unavailable;
    }
  }

  Future<void> unregisterChecklist(String checklistId) {
    return client.unregisterChecklist(checklistId);
  }

  Future<void> _showNotification(GeofenceReminderRegion region) async {
    await notificationService.showChecklistGeofenceReminder(
      checklistId: region.checklistId,
      checklistTitle: region.checklistTitle,
      slot: region.slot,
    );
  }

  List<GeofenceReminderRegion> _regionsFor({
    required String checklistId,
    required String checklistTitle,
    required List<ReminderTrigger> triggers,
  }) {
    final regions = <GeofenceReminderRegion>[];
    var slot = 0;
    for (final trigger in triggers) {
      if (trigger.type != ReminderTriggerType.location) {
        continue;
      }

      final latitude = trigger.latitude;
      final longitude = trigger.longitude;
      final radiusMeters = trigger.radiusMeters;
      final event = trigger.locationEvent;
      if (latitude == null ||
          longitude == null ||
          radiusMeters == null ||
          event == null) {
        continue;
      }

      regions.add(
        GeofenceReminderRegion(
          id: regionIdForChecklist(checklistId, slot),
          checklistId: checklistId,
          checklistTitle: checklistTitle,
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radiusMeters,
          event: event,
          slot: slot,
        ),
      );
      slot++;
    }

    return regions;
  }

  @visibleForTesting
  static String regionIdForChecklist(String checklistId, int slot) {
    return 'checklist:$checklistId:location:$slot';
  }
}
