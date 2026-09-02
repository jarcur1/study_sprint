import 'package:flutter_test/flutter_test.dart';

import 'package:study_sprint/main.dart';

void main() {
  testWidgets('focus timer tracks completed sessions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Focus Timer'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('Completed Sessions: 0'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:29'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:29'), findsOneWidget);
    expect(find.text('Completed Sessions: 0'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('Completed Sessions: 0'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Completed Sessions: 1'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('Completed Sessions: 1'), findsOneWidget);
  });
}
