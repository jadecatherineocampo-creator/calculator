import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_3/main.dart';

void main() {
  testWidgets('calculates a basic expression', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator-key-1')));
    await tester.tap(find.byKey(const ValueKey('calculator-key-+')));
    await tester.tap(find.byKey(const ValueKey('calculator-key-2')));
    await tester.tap(find.byKey(const ValueKey('calculator-key-=')));
    await tester.pump();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator-display')),
    );
    expect(display.data, '3');
  });

  testWidgets('handles division by zero and clears the error', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator-key-8')));
    await tester.tap(find.byKey(const ValueKey('calculator-key-÷')));
    await tester.tap(find.byKey(const ValueKey('calculator-key-0')));
    await tester.tap(find.byKey(const ValueKey('calculator-key-=')));
    await tester.pump();

    expect(find.text('Error'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('calculator-key-AC')));
    await tester.pump();

    expect(find.text('Error'), findsNothing);
  });
}
