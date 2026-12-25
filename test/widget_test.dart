import 'dart:typed_data';

import 'package:app_1/app/app.dart';
import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/store/data/product_service.dart';
import 'package:app_1/features/store/domain/models/demo_models.dart';
import 'package:app_1/features/store/presentation/pages/homepage.dart';
import 'package:app_1/features/store/presentation/widgets/bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('customer can open sign in from the homepage account icon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('homepage-nav-icon')), findsOneWidget);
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
          isAdmin: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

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
          isAdmin: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();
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

  testWidgets('admin can create, update, and delete PHP-backed products', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final productService = _FakeProductService();
    await tester.pumpWidget(
      _testApp(
        const AppUser(
          email: 'admin@example.com',
          displayName: 'Admin',
          isAnonymous: false,
          isAdmin: true,
        ),
        productService: productService,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Manage products'), findsOneWidget);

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

    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Edited aioli');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Edited aioli'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete product').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Edited aioli'), findsNothing);
  });
}

App _testApp([AppUser? user, _FakeProductService? productService]) => App(
  authService: _FakeAuthService(user),
  productService: productService ?? _FakeProductService(),
);

class _FakeAuthService implements AuthService {
  const _FakeAuthService(this.currentUser);

  @override
  final AppUser? currentUser;

  @override
  bool get isInitialized => true;

  @override
  Stream<AppUser?> get user => Stream<AppUser?>.value(currentUser);

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getAccessToken() async =>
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

  @override
  void dispose() {}
}

class _FakeProductService implements ProductService {
  final List<DemoProduct> products = [
    const DemoProduct(
      id: 'pasta',
      name: 'Roasted tomato pasta',
      description: 'Slow-roasted tomatoes, basil and parmesan.',
      category: 'Comfort',
      price: 14.50,
      image: 'assets/images/pexels-yente-van-eynde-1263034-2403391.jpg',
    ),
  ];

  int _nextId = 0;

  @override
  Future<List<DemoProduct>> getProducts() async => List.of(products);

  @override
  Future<DemoProduct> createProduct({
    required String name,
    required String description,
    required String category,
    required double price,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final product = DemoProduct(
      id: 'new-${++_nextId}',
      name: name,
      description: description,
      category: category,
      price: price,
      image: '',
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    products.insert(0, product);
    return product;
  }

  @override
  Future<DemoProduct> updateProduct({
    required DemoProduct product,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final updatedProduct = product.copyWith(
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    final index = products.indexWhere((item) => item.id == product.id);
    products[index] = updatedProduct;
    return updatedProduct;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    products.removeWhere((product) => product.id == productId);
  }
}
