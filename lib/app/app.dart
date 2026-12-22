import 'dart:async';

import 'package:app_1/core/theme/app_theme.dart';
import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/auth/presentation/pages/authenticated_page.dart';
import 'package:app_1/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/pages/add_food_page.dart';
import 'package:app_1/features/store/presentation/pages/admin_panel.dart';
import 'package:app_1/features/store/presentation/pages/all_products.dart';
import 'package:app_1/features/store/presentation/pages/cart_page.dart';
import 'package:app_1/features/store/presentation/pages/homepage.dart';
import 'package:app_1/features/store/presentation/pages/orders_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class App extends StatelessWidget {
  const App({super.key, this.authService});

  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(
          value: authService ?? FirebaseAuthService(),
        ),
        ChangeNotifierProvider(create: (_) => DemoStore()),
      ],
      child: MaterialApp(
        title: 'Appetit',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AuthIdentitySync(child: HomePage()),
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
          '/admin': (context) => const AdminPanel(),
        },
      ),
    );
  }
}

class _AuthIdentitySync extends StatefulWidget {
  const _AuthIdentitySync({required this.child});

  final Widget child;

  @override
  State<_AuthIdentitySync> createState() => _AuthIdentitySyncState();
}

class _AuthIdentitySyncState extends State<_AuthIdentitySync> {
  StreamSubscription<AppUser?>? _subscription;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subscription ??= context.read<AuthService>().user.listen((user) {
      if (!mounted) return;
      context.read<DemoStore>().setCurrentUserEmail(user?.email ?? '');
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
