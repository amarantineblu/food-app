import 'package:app_1/app/app.dart';
import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/pages/homepage.dart';
import 'package:app_1/features/store/presentation/widgets/bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('customer can open sign in from the homepage account icon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());

    expect(find.byKey(const Key('homepage-nav-icon')), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
    final navigation = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );
    expect(navigation.showSelectedLabels, isFalse);
    expect(navigation.showUnselectedLabels, isFalse);
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('authenticated user sees the dashboard from the account icon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        const AppUser(
          email: 'jamie@example.demo',
          displayName: 'Jamie Rivera',
          isAnonymous: false,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();

    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.textContaining('Welcome, Jamie Rivera'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('Dishes to explore'), findsOneWidget);
  });

  testWidgets('authenticated user can continue to checkout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        const AppUser(
          email: 'jamie@example.demo',
          displayName: 'Jamie Rivera',
          isAnonymous: false,
        ),
      ),
    );

    Navigator.of(tester.element(find.byType(HomePage))).pushNamed('/checkout');
    await tester.pumpAndSettle();

    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Continue to Paystack'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
  });

  testWidgets('checkout requires sign in and preserves the cart', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_testApp());
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Roasted tomato pasta'), findsOneWidget);
    await tester.ensureVisible(find.text('Roasted tomato pasta'));
    await tester.pumpAndSettle();
    final addButton = find.widgetWithText(ElevatedButton, 'Add').first;
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cart-nav-icon')));
    await tester.pumpAndSettle();
    expect(find.text('Roasted tomato pasta'), findsOneWidget);

    await tester.tap(find.text('Continue to checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Roasted tomato pasta'), findsOneWidget);
  });

  testWidgets('store layout adapts to phone and desktop widths', (
    WidgetTester tester,
  ) async {
    for (final size in [const Size(360, 800), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(_testApp());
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

    await tester.pumpWidget(_testApp());
    Provider.of<DemoStore>(
      tester.element(find.byType(BottomNavigationBarWidget)),
      listen: false,
    ).setCurrentUserEmail('admin@appetit.demo');
    await tester.pump();
    await tester.tap(find.byKey(const Key('admin-nav-icon')));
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

App _testApp([AppUser? user]) => App(authService: _FakeAuthService(user));

class _FakeAuthService implements AuthService {
  const _FakeAuthService(this.currentUser);

  @override
  final AppUser? currentUser;

  @override
  Stream<AppUser?> get user => Stream<AppUser?>.value(currentUser);

  @override
  Future<String?> getIdToken() async =>
      currentUser == null ? null : 'test-token';

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async => throw UnimplementedError();
}
