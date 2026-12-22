import 'package:app_1/app/app.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/widgets/bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('customer can open the dashboard from bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const App());

    expect(find.text('Homepage'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('Dishes to explore'), findsOneWidget);
  });

  testWidgets('customer can place a demo order from the cart', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const App());
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Roasted tomato pasta'), findsOneWidget);
    await tester.ensureVisible(find.text('Roasted tomato pasta'));
    await tester.pumpAndSettle();
    final addButton = find.widgetWithText(ElevatedButton, 'Add').first;
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart'));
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
    expect(find.textContaining('Pending payment (demo)'), findsOneWidget);
    await tester.tap(find.byType(ExpansionTile).first);
    await tester.pumpAndSettle();
    expect(find.text('Deliver to: 42 Garden Street'), findsOneWidget);
  });

  testWidgets('store layout adapts to phone and desktop widths', (
    WidgetTester tester,
  ) async {
    for (final size in [const Size(360, 800), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Appetit'), findsOneWidget);
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('demo admin can add products and manage sample users', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const App());
    Provider.of<DemoStore>(
      tester.element(find.byType(BottomNavigationBarWidget)),
      listen: false,
    ).setCurrentUserEmail('admin@appetit.demo');
    await tester.pump();
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('DEMO MODE · NOT SECURE OR PERSISTENT'), findsOneWidget);

    await tester.tap(find.byTooltip('Add product'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Demo aioli');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'A bright lemon herb dip.',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '5.25');
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    expect(find.text('Demo aioli'), findsOneWidget);

    await tester.tap(find.text('Users'));
    await tester.pumpAndSettle();
    expect(find.text('jamie@example.demo'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).at(1)).value, isTrue);
    await tester.tap(find.byType(Switch).at(1));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).at(1)).value, isFalse);
  });
}
