import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  await Hive.initFlutter();

  runApp(await builder());
}
