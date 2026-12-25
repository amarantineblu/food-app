import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/auth/presentation/pages/login_page.dart';
import 'package:app_1/features/store/presentation/pages/admin_panel.dart';
import 'package:app_1/features/store/presentation/pages/checkout_page.dart';
import 'package:app_1/features/store/presentation/pages/dashboard.dart';

enum AuthenticatedDestination { account, checkout, admin }

class AuthenticatedPage extends StatelessWidget {
  const AuthenticatedPage({super.key, required this.destination});

  final AuthenticatedDestination destination;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    return StreamBuilder<AppUser?>(
      stream: auth.user,
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        if (!auth.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null || user.isAnonymous) {
          return const LoginScreen();
        }
        return switch (destination) {
          AuthenticatedDestination.account =>
            user.isAdmin ? const AdminPanel() : DashboardPage(user: user),
          AuthenticatedDestination.checkout => const CheckoutPage(),
          AuthenticatedDestination.admin =>
            user.isAdmin ? const AdminPanel() : DashboardPage(user: user),
        };
      },
    );
  }
}
