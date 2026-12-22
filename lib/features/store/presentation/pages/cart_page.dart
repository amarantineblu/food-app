// ignore_for_file: avoid_print

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/store/presentation/widgets/bottom_navigation_bar.dart';

import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/domain/models/demo_models.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  // void _open(BuildContext context, String route) {
  //   Navigator.pushNamed(context, route);
  // }
  @override
  Widget build(BuildContext context) {
    print('CartPage build called');
    final store = context.watch<DemoStore>();
    final lines = store.cartLines;

    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body:
          lines.isEmpty
              ? const _EmptyCart()
              : SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 800;
                        final items = ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: lines.length,
                          separatorBuilder:
                              (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final line = lines[index];
                            return _CartItemTile(
                              line: line,
                              onIncrement:
                                  () => context.read<DemoStore>().addToCart(
                                    line.product,
                                  ),
                              onDecrement:
                                  () => context.read<DemoStore>().decrementCart(
                                    line.product.id,
                                  ),
                              onRemove:
                                  () => context
                                      .read<DemoStore>()
                                      .removeFromCart(line.product.id),
                            );
                          },
                        );
                        final summary = _CartSummary(
                          subtotal: store.cartTotal,
                          wide: wide,
                          onCheckout:
                              () => Navigator.pushNamed(context, '/checkout'),
                        );

                        if (wide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: items),
                              SizedBox(width: 350, child: summary),
                            ],
                          );
                        }
                        return Column(
                          children: [Expanded(child: items), summary],
                        );
                      },
                    ),
                  ),
                ),
              ),
      bottomNavigationBar: BottomNavigationBarWidget(
        currentIndex: 2,
        // onTap: (route) => _open(context, route),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final ({DemoProduct product, int quantity}) line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final product = line.product;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 76,
                height: 80,
                child:
                    product.imageBytes != null
                        ? Image.memory(product.imageBytes!, fit: BoxFit.contain)
                        : product.image.isEmpty
                        ? const _CartImageFallback()
                        : Image.asset(
                          product.image,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (context, error, stackTrace) =>
                                  const _CartImageFallback(),
                        ),
              ),
            ),
            const SizedBox(width: 10),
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
                    '\$${product.price.toStringAsFixed(2)} each',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      _QuantityButton(
                        icon: Icons.remove_rounded,
                        onTap: onDecrement,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${line.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      _QuantityButton(
                        icon: Icons.add_rounded,
                        onTap: onIncrement,
                      ),
                      const Spacer(),
                      Text(
                        '\$${(product.price * line.quantity).toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove item',
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E9),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 17, color: const Color(0xFFE87345)),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.subtotal,
    required this.onCheckout,
    required this.wide,
  });

  final double subtotal;
  final VoidCallback onCheckout;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.fromLTRB(16, wide ? 16 : 0, 16, 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Order summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            _SummaryRow(label: 'Subtotal', amount: subtotal),
            const SizedBox(height: 8),
            _SummaryRow(label: 'Delivery', amount: 0),
            const Divider(height: 24),
            _SummaryRow(label: 'Total', amount: subtotal, bold: true),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCheckout,
              child: const Text('Continue to checkout'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Demo checkout only — no payment will be taken.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF8C7E75)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.amount,
    this.bold = false,
  });

  final String label;
  final double amount;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style =
        bold
            ? const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)
            : null;
    return Row(
      children: [
        Text(label, style: style),
        const Spacer(),
        Text('\$${amount.toStringAsFixed(2)}', style: style),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 54,
              color: Color(0xFFE87345),
            ),
            const SizedBox(height: 12),
            Text(
              'Your cart is waiting',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text('Add something delicious from the menu.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, '/all-food'),
              child: const Text('Browse menu'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartImageFallback extends StatelessWidget {
  const _CartImageFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF5EDE6),
      child: Icon(Icons.restaurant_rounded, color: Color(0xFFB7A89D)),
    );
  }
}
