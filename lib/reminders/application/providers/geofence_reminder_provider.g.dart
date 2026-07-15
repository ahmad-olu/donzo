// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geofence_reminder_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(geofenceReminderClient)
final geofenceReminderClientProvider = GeofenceReminderClientProvider._();

final class GeofenceReminderClientProvider
    extends
        $FunctionalProvider<
          GeofenceReminderClient,
          GeofenceReminderClient,
          GeofenceReminderClient
        >
    with $Provider<GeofenceReminderClient> {
  GeofenceReminderClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geofenceReminderClientProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geofenceReminderClientHash();

  @$internal
  @override
  $ProviderElement<GeofenceReminderClient> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GeofenceReminderClient create(Ref ref) {
    return geofenceReminderClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeofenceReminderClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeofenceReminderClient>(value),
    );
  }
}

String _$geofenceReminderClientHash() =>
    r'e9be0b3a116cfa7cd950e8ebfb71d00acec3c0b1';

@ProviderFor(geofenceReminderService)
final geofenceReminderServiceProvider = GeofenceReminderServiceProvider._();

final class GeofenceReminderServiceProvider
    extends
        $FunctionalProvider<
          GeofenceReminderService,
          GeofenceReminderService,
          GeofenceReminderService
        >
    with $Provider<GeofenceReminderService> {
  GeofenceReminderServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geofenceReminderServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geofenceReminderServiceHash();

  @$internal
  @override
  $ProviderElement<GeofenceReminderService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GeofenceReminderService create(Ref ref) {
    return geofenceReminderService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeofenceReminderService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeofenceReminderService>(value),
    );
  }
}

String _$geofenceReminderServiceHash() =>
    r'781891093c80cca20d9fcbf8b4ef122d960fd5af';
