// Ignore for testing purposes
// ignore_for_file: prefer_const_constructors

import 'package:donezo/app/app.dart';
import 'package:donezo/checklists/checklists.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('App', () {
    testWidgets('renders ChecklistsHomePage', (tester) async {
      await tester.pumpWidget(App());
      expect(find.byType(ChecklistsHomePage), findsOneWidget);
    });
  });
}
