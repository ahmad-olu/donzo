import 'package:geolocator/geolocator.dart';

enum LocationPermissionState {
  denied,
  deniedForever,
  whileInUse,
  always,
  unableToDetermine,
}

enum LocationCaptureFailure {
  servicesDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  unavailable,
}

class CapturedLocation {
  const CapturedLocation({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class LocationCaptureResult {
  const LocationCaptureResult._({
    this.location,
    this.failure,
  });

  const LocationCaptureResult.success(CapturedLocation location)
    : this._(location: location);

  const LocationCaptureResult.failure(LocationCaptureFailure failure)
    : this._(failure: failure);

  final CapturedLocation? location;
  final LocationCaptureFailure? failure;

  bool get isSuccess => location != null;
}

abstract interface class LocationReminderClient {
  Future<bool> isLocationServiceEnabled();

  Future<LocationPermissionState> checkPermission();

  Future<LocationPermissionState> requestPermission();

  Future<CapturedLocation> getCurrentLocation();
}

class GeolocatorLocationReminderClient implements LocationReminderClient {
  @override
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<LocationPermissionState> checkPermission() async {
    return _mapPermission(await Geolocator.checkPermission());
  }

  @override
  Future<LocationPermissionState> requestPermission() async {
    return _mapPermission(await Geolocator.requestPermission());
  }

  @override
  Future<CapturedLocation> getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return CapturedLocation(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  LocationPermissionState _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.denied => LocationPermissionState.denied,
      LocationPermission.deniedForever => LocationPermissionState.deniedForever,
      LocationPermission.whileInUse => LocationPermissionState.whileInUse,
      LocationPermission.always => LocationPermissionState.always,
      LocationPermission.unableToDetermine =>
        LocationPermissionState.unableToDetermine,
    };
  }
}

class LocationReminderService {
  LocationReminderService(this._client);

  final LocationReminderClient _client;

  Future<LocationCaptureResult> captureCurrentLocation() async {
    try {
      final serviceEnabled = await _client.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationCaptureResult.failure(
          LocationCaptureFailure.servicesDisabled,
        );
      }

      var permission = await _client.checkPermission();
      if (permission == LocationPermissionState.denied) {
        permission = await _client.requestPermission();
      }

      if (permission == LocationPermissionState.denied) {
        return const LocationCaptureResult.failure(
          LocationCaptureFailure.permissionDenied,
        );
      }

      if (permission == LocationPermissionState.deniedForever) {
        return const LocationCaptureResult.failure(
          LocationCaptureFailure.permissionPermanentlyDenied,
        );
      }

      if (permission != LocationPermissionState.whileInUse &&
          permission != LocationPermissionState.always) {
        return const LocationCaptureResult.failure(
          LocationCaptureFailure.unavailable,
        );
      }

      return LocationCaptureResult.success(
        await _client.getCurrentLocation(),
      );
    } on Exception {
      return const LocationCaptureResult.failure(
        LocationCaptureFailure.unavailable,
      );
    }
  }
}
