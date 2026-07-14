import 'dart:io';

import 'package:path_provider_linux/path_provider_linux.dart';

void registerPathProviderImplementation() {
  if (Platform.isLinux) {
    PathProviderLinux.registerWith();
  }
}
