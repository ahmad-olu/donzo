import 'package:donezo/app/app.dart';
import 'package:donezo/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
