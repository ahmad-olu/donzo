// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_notification_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reminderNotificationClient)
final reminderNotificationClientProvider =
    ReminderNotificationClientProvider._();

final class ReminderNotificationClientProvider
    extends
        $FunctionalProvider<
          ReminderNotificationClient,
          ReminderNotificationClient,
          ReminderNotificationClient
        >
    with $Provider<ReminderNotificationClient> {
  ReminderNotificationClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderNotificationClientProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderNotificationClientHash();

  @$internal
  @override
  $ProviderElement<ReminderNotificationClient> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReminderNotificationClient create(Ref ref) {
    return reminderNotificationClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderNotificationClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderNotificationClient>(value),
    );
  }
}

String _$reminderNotificationClientHash() =>
    r'97444c371f80a03bbe78fdcd7d21f990d061dceb';

@ProviderFor(reminderNotificationService)
final reminderNotificationServiceProvider =
    ReminderNotificationServiceProvider._();

final class ReminderNotificationServiceProvider
    extends
        $FunctionalProvider<
          ReminderNotificationService,
          ReminderNotificationService,
          ReminderNotificationService
        >
    with $Provider<ReminderNotificationService> {
  ReminderNotificationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderNotificationServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderNotificationServiceHash();

  @$internal
  @override
  $ProviderElement<ReminderNotificationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReminderNotificationService create(Ref ref) {
    return reminderNotificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderNotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderNotificationService>(value),
    );
  }
}

String _$reminderNotificationServiceHash() =>
    r'4e390f56e1faee7303ce669ae6cf8e508b95ea24';
