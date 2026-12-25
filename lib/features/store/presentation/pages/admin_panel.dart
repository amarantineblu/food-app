import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/domain/models/demo_models.dart';

import 'add_food_page.dart';

class AdminPanel extends StatelessWidget {
  // final AppUser user;
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin panel'),
              Text(
                'DEMO MODE · NOT SECURE OR PERSISTENT',
                style: TextStyle(
                  color: Color(0xFF8C7E75),
                  fontSize: 9,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Add product',
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddFoodPage(),
                    ),
                  ),
              icon: const Icon(Icons.add_box_outlined),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Products'),
              Tab(icon: Icon(Icons.people_outline_rounded), text: 'Users'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Orders'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_AdminProductsTab(), _AdminUsersTab(), _AdminOrdersTab()],
        ),
      ),
    );
  }
}

class _AdminProductsTab extends StatelessWidget {
  const _AdminProductsTab();

  @override
  Widget build(BuildContext context) {
    final products = context.watch<DemoStore>().products;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child:
            products.isEmpty
                ? const Center(
                  child: Text('No products yet. Add one to begin.'),
                )
                : LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        constraints.maxWidth >= 900
                            ? 3
                            : constraints.maxWidth >= 580
                            ? 2
                            : 1;
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: products.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 158,
                      ),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return _AdminProductTile(product: product);
                      },
                    );
                  },
                ),
      ),
    );
  }
}

class _AdminProductTile extends StatelessWidget {
  const _AdminProductTile({required this.product});

  final DemoProduct product;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: SizedBox(
                width: 96,
                height: 128,
                child:
                    product.imageBytes != null
                        ? Image.memory(product.imageBytes!, fit: BoxFit.contain)
                        : product.image.isEmpty
                        ? const _AdminImagePlaceholder()
                        : Image.asset(
                          product.image,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (context, error, stackTrace) =>
                                  const _AdminImagePlaceholder(),
                        ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.category} · \$${product.price.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => AddFoodPage(product: product),
                              ),
                            ),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                      ),
                      IconButton(
                        tooltip: 'Delete product',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _confirmDelete(context),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFB94732),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete product?'),
            content: Text('Remove ${product.name} from the demo menu?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (shouldDelete == true && context.mounted) {
      context.read<DemoStore>().deleteProduct(product.id);
    }
  }
}

class _AdminUsersTab extends StatelessWidget {
  const _AdminUsersTab();

  @override
  Widget build(BuildContext context) {
    final users = context.watch<DemoStore>().users;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Sample accounts only. Role and access changes are not saved or enforced by a server.',
                  style: TextStyle(height: 1.4),
                ),
              ),
            ),
            for (final user in users)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 470;
                      final identity = ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFFFF1E9),
                          child: Text(
                            user.name
                                .split(' ')
                                .map((part) => part[0])
                                .take(2)
                                .join(),
                            style: const TextStyle(
                              color: Color(0xFFE87345),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(user.name),
                        subtitle: Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                      final controls = Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DropdownButton<String>(
                            value: user.role,
                            items: const [
                              DropdownMenuItem(
                                value: 'Customer',
                                child: Text('Customer'),
                              ),
                              DropdownMenuItem(
                                value: 'Admin',
                                child: Text('Admin'),
                              ),
                            ],
                            onChanged:
                                user.email == 'admin@appetit.demo'
                                    ? null
                                    : (role) {
                                      if (role != null) {
                                        context.read<DemoStore>().setUserRole(
                                          user,
                                          role,
                                        );
                                      }
                                    },
                          ),
                          Switch(
                            value: user.isActive,
                            onChanged:
                                user.email == 'admin@appetit.demo'
                                    ? null
                                    : (_) => context
                                        .read<DemoStore>()
                                        .toggleUserActive(user),
                          ),
                        ],
                      );
                      return compact
                          ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [identity, controls],
                          )
                          : Row(
                            children: [Expanded(child: identity), controls],
                          );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AdminOrdersTab extends StatelessWidget {
  const _AdminOrdersTab();

  static const _statuses = [
    'Pending payment (demo)',
    'Preparing (demo)',
    'Ready (demo)',
    'Completed (demo)',
    'Cancelled (demo)',
  ];

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<DemoStore>().orders;
    if (orders.isEmpty) {
      return const Center(child: Text('Demo orders will appear here.'));
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final order = orders[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.number,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text('\$${order.total.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${order.lines.length} items · ${order.address}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue:
                          _statuses.contains(order.status)
                              ? order.status
                              : _statuses.first,
                      decoration: const InputDecoration(
                        labelText: 'Demo order status',
                        isDense: true,
                      ),
                      items:
                          _statuses
                              .map(
                                (status) => DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                ),
                              )
                              .toList(),
                      onChanged: (status) {
                        if (status != null) {
                          context.read<DemoStore>().updateOrderStatus(
                            order,
                            status,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AdminImagePlaceholder extends StatelessWidget {
  const _AdminImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF5EDE6),
      child: Icon(Icons.restaurant_rounded, color: Color(0xFFB7A89D)),
    );
  }
}
