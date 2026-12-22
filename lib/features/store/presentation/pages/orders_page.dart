import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/widgets/bottom_navigation_bar.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<DemoStore>().orders;
    return Scaffold(
      appBar: AppBar(title: const Text('Your orders')),
      body:
          orders.isEmpty
              ? const _EmptyOrders()
              : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: orders.length,
                    separatorBuilder:
                        (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return Card(
                        child: ExpansionTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFF1E9),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              color: Color(0xFFE87345),
                            ),
                          ),
                          title: Text(
                            order.number,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${order.lines.length} items · ${_formatDate(order.createdAt)}\n${order.status}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            '\$${order.total.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16,
                          ),
                          children: [
                            for (final line in order.lines)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${line.quantity} × ${line.name}',
                                      ),
                                    ),
                                    Text('\$${line.total.toStringAsFixed(2)}'),
                                  ],
                                ),
                              ),
                            const Divider(),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Deliver to: ${order.address}'),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Status: ${order.status}',
                                style: const TextStyle(
                                  color: Color(0xFFE87345),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
      floatingActionButton:
          orders.isEmpty
              ? null
              : FloatingActionButton.extended(
                onPressed: () => Navigator.pushNamed(context, '/all-food'),
                icon: const Icon(Icons.restaurant_menu_rounded),
                label: const Text('Order again'),
              ),
      bottomNavigationBar: const BottomNavigationBarWidget(
        currentIndex: 3,
      ),
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 52,
              color: Color(0xFFE87345),
            ),
            const SizedBox(height: 12),
            Text(
              'No orders yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Your order history will appear here.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, '/all-food'),
              child: const Text('Explore the menu'),
            ),
          ],
        ),
      ),
    );
  }
}
