import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/store/application/store_controller.dart';

class BottomNavigationBarWidget extends StatelessWidget {
  final int currentIndex;
  // int _onTap = 0;

  const BottomNavigationBarWidget({
    super.key,
    required this.currentIndex,
    // required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<DemoStore>().isAdmin;
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: const Color(0xFFA8431E),
      unselectedItemColor: const Color(0xFF62544D),
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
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
            Navigator.pushNamed(context, isAdmin ? '/admin' : '/dashboard');
            break;
        }
      },
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          label: 'Homepage',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.fastfood),
          label: 'All Food',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart),
          label: 'Cart',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(
            isAdmin ? Icons.admin_panel_settings : Icons.dashboard_outlined,
          ),
          label: isAdmin ? 'Admin' : 'Dashboard',
        ),
      ],
    );
  }
}
