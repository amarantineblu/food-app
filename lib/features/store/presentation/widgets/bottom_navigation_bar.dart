import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/auth/data/auth_service.dart';

class BottomNavigationBarWidget extends StatelessWidget {
  final int currentIndex;

  const BottomNavigationBarWidget({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    return StreamBuilder<AppUser?>(
      stream: auth.user,
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        final isAdmin = snapshot.data?.isAdmin == true;
        final items = <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_rounded, key: Key('homepage-nav-icon')),
            label: 'Homepage',
            tooltip: 'Homepage',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.fastfood, key: Key('all-food-nav-icon')),
            label: 'All Food',
            tooltip: 'All Food',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart, key: Key('cart-nav-icon')),
            label: 'Cart',
            tooltip: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long, key: Key('orders-nav-icon')),
            label: 'Orders',
            tooltip: 'Orders',
          ),
        ];
        if (isAdmin) {
          items.add(
            const BottomNavigationBarItem(
              icon: Icon(
                Icons.admin_panel_settings,
                key: Key('admin-nav-icon'),
              ),
              label: 'Admin',
              tooltip: 'Admin',
            ),
          );
        }

        return BottomNavigationBar(
          currentIndex: currentIndex,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFA8431E),
          unselectedItemColor: const Color(0xFF62544D),
          onTap: (currentIndex) {
            switch (currentIndex) {
              case 0:
                Navigator.pushNamed(context, '/homepage');
                break;
              case 1:
                Navigator.pushNamed(context, '/all-food');
                break;
              case 2:
                Navigator.pushNamed(context, '/cart');
                break;
              case 3:
                Navigator.pushNamed(context, '/orders');
                break;
              case 4:
                if (isAdmin) Navigator.pushNamed(context, '/admin');
                break;
            }
          },
          items: items,
        );
      },
    );
  }
}
