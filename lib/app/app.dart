import 'package:app_1/core/theme/app_theme.dart';
import 'package:app_1/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:app_1/features/auth/presentation/pages/login_page.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/pages/add_food_page.dart';
import 'package:app_1/features/store/presentation/pages/admin_panel.dart';
import 'package:app_1/features/store/presentation/pages/all_products.dart';
import 'package:app_1/features/store/presentation/pages/cart_page.dart';
import 'package:app_1/features/store/presentation/pages/checkout_page.dart';
import 'package:app_1/features/store/presentation/pages/dashboard.dart';
import 'package:app_1/features/store/presentation/pages/homepage.dart';
import 'package:app_1/features/store/presentation/pages/orders_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DemoStore(),
      child: MaterialApp(
        title: 'Appetit',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomePage(),
        routes: {
          '/login-page': (context) => const LoginScreen(),
          '/homepage': (context) => const HomePage(),
          '/dashboard': (context) => const DashboardPage(),
          '/forgot-password': (context) => const ForgotPassword(),
          '/add-food': (context) => const AddFoodPage(),
          '/all-food': (context) => const AllProducts(),
          '/cart': (context) => const CartPage(),
          '/checkout': (context) => const CheckoutPage(),
          '/orders': (context) => const OrdersPage(),
          '/admin': (context) => const AdminPanel(),
        },
      ),
    );
  }
}
