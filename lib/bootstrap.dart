import 'dart:async';
import 'dart:developer';

import 'package:donezo/storage/path_provider_registration.dart';
import 'package:donezo/storage/storage_migration.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  registerPathProviderImplementation();
  await Hive.initFlutter();
  await migrateStorage();

  runApp(await builder());
}
