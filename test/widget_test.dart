import 'package:flutter_test/flutter_test.dart';

import 'package:study_sprint/main.dart';

void main() {
  testWidgets('configures a topic and sprint duration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Focus Timer'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'General Study'), findsOneWidget);
    expect(find.text('Sprint length'), findsOneWidget);
    expect(find.text('30 sec'), findsOneWidget);
    expect(find.text('1 min'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('Completed Sessions: 0'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Algorithms');
    await tester.tap(find.text('1 min'));
    await tester.pump();
    expect(find.text('01:00'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:59'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '1 min'))
          .onSelected,
      isNull,
    );

    await tester.tap(find.text('Pause'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:59'), findsOneWidget);
    expect(find.text('Completed Sessions: 0'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);

    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('01:00'), findsOneWidget);
    expect(find.text('Completed Sessions: 0'), findsOneWidget);

    await tester.tap(find.text('5 min'));
    await tester.pump();
    expect(find.text('05:00'), findsOneWidget);
  });
}
