// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_reminder_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(locationReminderClient)
final locationReminderClientProvider = LocationReminderClientProvider._();

final class LocationReminderClientProvider
    extends
        $FunctionalProvider<
          LocationReminderClient,
          LocationReminderClient,
          LocationReminderClient
        >
    with $Provider<LocationReminderClient> {
  LocationReminderClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationReminderClientProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationReminderClientHash();

  @$internal
  @override
  $ProviderElement<LocationReminderClient> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocationReminderClient create(Ref ref) {
    return locationReminderClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationReminderClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationReminderClient>(value),
    );
  }
}

String _$locationReminderClientHash() =>
    r'8b6e8c98e28938b66cbe4aa30c6bf60387eaf152';

@ProviderFor(locationReminderService)
final locationReminderServiceProvider = LocationReminderServiceProvider._();

final class LocationReminderServiceProvider
    extends
        $FunctionalProvider<
          LocationReminderService,
          LocationReminderService,
          LocationReminderService
        >
    with $Provider<LocationReminderService> {
  LocationReminderServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationReminderServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationReminderServiceHash();

  @$internal
  @override
  $ProviderElement<LocationReminderService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocationReminderService create(Ref ref) {
    return locationReminderService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationReminderService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationReminderService>(value),
    );
  }
}

String _$locationReminderServiceHash() =>
    r'1cf99685e7f9b3a79c327d93b4b1c2fcdc92872e';
