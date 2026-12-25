import 'dart:async';

import 'package:app_1/core/network/api_client.dart';
import 'package:app_1/core/theme/app_theme.dart';
import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/auth/presentation/pages/authenticated_page.dart';
import 'package:app_1/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:app_1/features/store/application/product_catalog_controller.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/data/product_service.dart';
import 'package:app_1/features/store/presentation/pages/add_food_page.dart';
import 'package:app_1/features/store/presentation/pages/admin_panel.dart';
import 'package:app_1/features/store/presentation/pages/all_products.dart';
import 'package:app_1/features/store/presentation/pages/cart_page.dart';
import 'package:app_1/features/store/presentation/pages/homepage.dart';
import 'package:app_1/features/store/presentation/pages/orders_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class App extends StatelessWidget {
  const App({super.key, this.authService, this.productService});

  final AuthService? authService;
  final ProductService? productService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(
          create: (_) => ApiClient(),
          dispose: (_, apiClient) => apiClient.close(),
        ),
        Provider<AuthService>(
          create:
              (context) =>
                  authService ??
                  PhpAuthService(apiClient: context.read<ApiClient>()),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider(create: (_) => DemoStore()),
        ChangeNotifierProvider<ProductCatalogController>(
          create: (context) {
            final controller = ProductCatalogController(
              productService:
                  productService ??
                  PhpProductService(
                    apiClient: context.read<ApiClient>(),
                    authService: context.read<AuthService>(),
                  ),
            );
            unawaited(controller.loadProducts());
            return controller;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Appetit',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AuthInitializer(child: HomePage()),
        routes: {
          '/login-page':
              (context) => const AuthenticatedPage(
                destination: AuthenticatedDestination.account,
              ),
          '/account':
              (context) => const AuthenticatedPage(
                destination: AuthenticatedDestination.account,
              ),
          '/homepage': (context) => const HomePage(),
          '/dashboard':
              (context) => const AuthenticatedPage(
                destination: AuthenticatedDestination.account,
              ),
          '/forgot-password': (context) => const ForgotPassword(),
          '/add-food': (context) => const AddFoodPage(),
          '/all-food': (context) => const AllProducts(),
          '/cart': (context) => const CartPage(),
          '/checkout':
              (context) => const AuthenticatedPage(
                destination: AuthenticatedDestination.checkout,
              ),
          '/orders': (context) => const OrdersPage(),
          '/admin':
              (context) => const AuthenticatedPage(
                destination: AuthenticatedDestination.admin,
              ),
        },
      ),
    );
  }
}

class _AuthInitializer extends StatefulWidget {
  const _AuthInitializer({required this.child});

  final Widget child;

  @override
  State<_AuthInitializer> createState() => _AuthInitializerState();
}

class _AuthInitializerState extends State<_AuthInitializer> {
  late Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = context.read<AuthService>().initialize();
  }

  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _initialization,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to restore your sign-in session.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(
                        () =>
                            _initialization =
                                context.read<AuthService>().initialize(),
                      );
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return widget.child;
    },
  );
}
