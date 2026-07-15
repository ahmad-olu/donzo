import 'package:donezo/reminders/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocationReminderService', () {
    test('requests permission only when capturing current location', () async {
      final client = _FakeLocationReminderClient(
        checkPermissionState: LocationPermissionState.denied,
        location: const CapturedLocation(
          latitude: 6.5244,
          longitude: 3.3792,
        ),
      );
      final service = LocationReminderService(client);

      final result = await service.captureCurrentLocation();

      expect(result.location?.latitude, 6.5244);
      expect(result.location?.longitude, 3.3792);
      expect(client.requestPermissionCount, 1);
      expect(client.getCurrentLocationCount, 1);
    });

    test(
      'does not request permission when location services are disabled',
      () async {
        final client = _FakeLocationReminderClient(serviceEnabled: false);
        final service = LocationReminderService(client);

        final result = await service.captureCurrentLocation();

        expect(result.failure, LocationCaptureFailure.servicesDisabled);
        expect(client.requestPermissionCount, 0);
        expect(client.getCurrentLocationCount, 0);
      },
    );

    test(
      'returns permission denied when permission request is denied',
      () async {
        final client = _FakeLocationReminderClient(
          checkPermissionState: LocationPermissionState.denied,
          requestPermissionState: LocationPermissionState.denied,
        );
        final service = LocationReminderService(client);

        final result = await service.captureCurrentLocation();

        expect(result.failure, LocationCaptureFailure.permissionDenied);
        expect(client.requestPermissionCount, 1);
        expect(client.getCurrentLocationCount, 0);
      },
    );
  });
}

class _FakeLocationReminderClient implements LocationReminderClient {
  _FakeLocationReminderClient({
    this.serviceEnabled = true,
    this.checkPermissionState = LocationPermissionState.whileInUse,
    this.requestPermissionState = LocationPermissionState.whileInUse,
    this.location = const CapturedLocation(latitude: 0, longitude: 0),
  });

  final bool serviceEnabled;
  final LocationPermissionState checkPermissionState;
  final LocationPermissionState requestPermissionState;
  final CapturedLocation location;
  int requestPermissionCount = 0;
  int getCurrentLocationCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async {
    return serviceEnabled;
  }

  @override
  Future<LocationPermissionState> checkPermission() async {
    return checkPermissionState;
  }

  @override
  Future<LocationPermissionState> requestPermission() async {
    requestPermissionCount++;
    return requestPermissionState;
  }

  @override
  Future<CapturedLocation> getCurrentLocation() async {
    getCurrentLocationCount++;
    return location;
  }
}
