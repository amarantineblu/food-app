import 'package:app_1/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('customer can place a demo order from the cart', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Roasted tomato pasta'), findsOneWidget);
    await tester.ensureVisible(find.text('Roasted tomato pasta'));
    await tester.pumpAndSettle();
    final addButton = find.widgetWithText(ElevatedButton, 'Add').first;
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();
    expect(find.text('Roasted tomato pasta'), findsOneWidget);

    await tester.tap(find.text('Continue to checkout'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      '42 Garden Street',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '5551234567');
    await tester.tap(find.text('Place demo order'));
    await tester.pumpAndSettle();

    expect(find.text('AP-1001'), findsOneWidget);
    await tester.tap(find.text('AP-1001'));
    await tester.pumpAndSettle();
    expect(find.text('Pending payment (demo)'), findsOneWidget);
    expect(find.text('Deliver to: 42 Garden Street'), findsOneWidget);
  });

  testWidgets('store layout adapts to phone and desktop widths', (
    WidgetTester tester,
  ) async {
    for (final size in [const Size(360, 800), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Appetit'), findsOneWidget);
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
