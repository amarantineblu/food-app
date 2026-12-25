import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/store/application/product_catalog_controller.dart';
import 'package:app_1/features/store/domain/models/store_models.dart';
import 'package:app_1/features/store/presentation/pages/add_food_page.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductCatalogController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage products'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout),
          ),
          IconButton(
            tooltip: 'Add product',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddFoodPage()),
                ),
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: _buildProducts(context, catalog),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await context.read<AuthService>().signOut();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to sign out: $error')),
      );
    }
  }

  Widget _buildProducts(
    BuildContext context,
    ProductCatalogController catalog,
  ) {
    if (catalog.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (catalog.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(catalog.errorMessage!),
            TextButton(
              onPressed: catalog.loadProducts,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (catalog.products.isEmpty) {
      return const Center(child: Text('No products yet. Add one to begin.'));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 580
                ? 2
                : 1;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: catalog.products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 158,
          ),
          itemBuilder: (context, index) {
            return _AdminProductTile(product: catalog.products[index]);
          },
        );
      },
    );
  }
}

class _AdminProductTile extends StatelessWidget {
  const _AdminProductTile({required this.product});

  final Product product;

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
                child: _ProductImage(product: product),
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
            content: Text('Remove ${product.name} from the menu?'),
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
    if (shouldDelete != true || !context.mounted) return;
    try {
      await context.read<ProductCatalogController>().deleteProduct(product.id);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete product: $error')),
      );
    }
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(product.image);
    if (uri != null && {'http', 'https'}.contains(uri.scheme)) {
      return Image.network(
        product.image,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
      );
    }
    if (product.imageBytes != null) {
      return Image.memory(
        product.imageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
      );
    }
    if (product.image.isNotEmpty) {
      return Image.asset(
        product.image,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
      );
    }
    return const _ImagePlaceholder();
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF5EDE6),
      child: Center(
        child: Icon(Icons.restaurant_rounded, color: Color(0xFFB7A89D)),
      ),
    );
  }
}
