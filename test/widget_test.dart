import 'package:app_1/pages/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard filters the recipe collection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MyDashBoard()));

    expect(find.text('Good food,\nmade simple.'), findsOneWidget);
    await tester.tap(find.text('Quick'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('A quick little treat'), findsOneWidget);
    expect(find.text('Sunday brunch bowl'), findsNothing);
    await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('A quick little treat'), findsOneWidget);
    expect(find.text('Sunday brunch bowl'), findsNothing);
  });
}
