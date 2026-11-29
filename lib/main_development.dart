import 'package:donezo/app/app.dart';
import 'package:donezo/bootstrap.dart';
import 'package:donezo/development_seed.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  await bootstrap(() async {
    await seedDevelopmentData();
    return const ProviderScope(child: App());
  });
}
