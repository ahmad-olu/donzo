import 'package:donezo/app/app.dart';
import 'package:donezo/checklists/checklists.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('App', () {
    testWidgets('renders ChecklistsHomePage', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: App()));
      expect(find.byType(ChecklistsHomePage), findsOneWidget);
    });
  });
}
