import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/store/application/product_catalog_controller.dart';
import 'package:app_1/features/store/application/store_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DemoStore>();
    final productCount =
        context.watch<ProductCatalogController>().products.length;
    final size = MediaQuery.sizeOf(context);
    final columns = size.width >= 760 ? 3 : 1;
    final name = user.displayName?.trim();
    final greetingName =
        name == null || name.isEmpty ? user.email ?? 'there' : name;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your dashboard'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              try {
                await context.read<AuthService>().signOut();
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Unable to sign out: $error')),
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Welcome, $greetingName. Here is your Appetit activity.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: columns == 1 ? 2.8 : 1.5,
                  children: [
                    _DashboardStat(
                      label: 'Orders',
                      value: '${store.orders.length}',
                      icon: Icons.receipt_long_outlined,
                    ),
                    _DashboardStat(
                      label: 'Items in cart',
                      value: '${store.cartItemCount}',
                      icon: Icons.shopping_bag_outlined,
                    ),
                    _DashboardStat(
                      label: 'Dishes to explore',
                      value: '$productCount',
                      icon: Icons.restaurant_menu,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Quick links',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.fastfood_outlined),
                        title: const Text('Browse the menu'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(context, '/all-food'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: const Text('View your orders'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(context, '/orders'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.shopping_bag_outlined),
                        title: const Text('Open your cart'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(context, '/cart'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardStat extends StatelessWidget {
  const _DashboardStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: Theme.of(context).textTheme.titleLarge),
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
