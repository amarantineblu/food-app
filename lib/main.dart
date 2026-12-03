import 'package:app_1/pages/add_food_page.dart';
import 'package:app_1/pages/admin_panel.dart';
import 'package:app_1/pages/all_products.dart';
import 'package:app_1/pages/cart_page.dart';
import 'package:app_1/pages/checkout_page.dart';
import 'package:app_1/pages/dashboard.dart';
import 'package:app_1/pages/forgot_password.dart';
import 'package:app_1/pages/login.dart';
import 'package:app_1/pages/orders_page.dart';
import 'package:app_1/services/demo_store.dart';
import 'package:app_1/util/consts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const _background = Color(0xFFFFF9F4);
  static const _ink = Color(0xFF30241F);
  static const _accent = Color(0xFFE87345);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DemoStore(),
      child: MaterialApp(
        title: 'Appetit',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: poppins,
          colorScheme: ColorScheme.fromSeed(
            seedColor: _accent,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: _background,
          appBarTheme: const AppBarTheme(
            backgroundColor: _background,
            foregroundColor: _ink,
            centerTitle: false,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFFF0E8E1)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFF0E8E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFF0E8E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _accent, width: 1.5),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: _accent.withValues(alpha: 0.12),
            labelTextStyle: WidgetStateProperty.all(
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        home: const MyDashBoard(),
        routes: {
          '/login-page': (context) => const LoginScreen(),
          '/dashboard': (context) => const MyDashBoard(),
          '/forgot-password': (context) => ForgotPassword(),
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
