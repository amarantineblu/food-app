import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/store/presentation/widgets/bottom_navigation_bar.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/widgets/store_product_card.dart';

class AllProducts extends StatefulWidget {
  const AllProducts({super.key});

  @override
  State<AllProducts> createState() => _AllProductsState();
}

class _AllProductsState extends State<AllProducts> {
  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'All';

    void _open(String route) => Navigator.pushNamed(context, route);


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DemoStore>();
    final categories = [
      'All',
      ...store.products.map((item) => item.category).toSet(),
    ];
    final filtered =
        store.products.where((product) {
          final matchesCategory =
              _category == 'All' || product.category == _category;
          final query = _query.trim().toLowerCase();
          final matchesSearch =
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.description.toLowerCase().contains(query);
          return matchesCategory && matchesSearch;
        }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('The menu'),
        actions: [
          IconButton(
            tooltip: 'Open cart',
            onPressed: () => Navigator.pushNamed(context, '/cart'),
            icon: Badge(
              isLabelVisible: store.cartItemCount > 0,
              label: Text('${store.cartItemCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                final columns =
                    constraints.maxWidth >= 1050
                        ? 4
                        : constraints.maxWidth >= 700
                        ? 3
                        : 2;
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 32 : 16,
                    12,
                    wide ? 32 : 16,
                    20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: 'Search dishes or ingredients',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon:
                              _query.isEmpty
                                  ? null
                                  : IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          separatorBuilder:
                              (context, index) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return ChoiceChip(
                              label: Text(category),
                              selected: _category == category,
                              showCheckmark: false,
                              onSelected: (_) {
                                setState(() => _category = category);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child:
                            filtered.isEmpty
                                ? const _EmptyMenu()
                                : GridView.builder(
                                  itemCount: filtered.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        crossAxisSpacing: 14,
                                        mainAxisSpacing: 14,
                                        childAspectRatio:
                                            constraints.maxWidth < 380
                                                ? 0.62
                                                : 0.72,
                                      ),
                                  itemBuilder: (context, index) {
                                    final product = filtered[index];
                                    return StoreProductCard(
                                      product: product,
                                      onAdd: () {
                                        context.read<DemoStore>().addToCart(
                                          product,
                                        );
                                        ScaffoldMessenger.of(context)
                                          ..hideCurrentSnackBar()
                                          ..showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${product.name} added to cart',
                                              ),
                                              duration: const Duration(
                                                seconds: 1,
                                              ),
                                            ),
                                          );
                                      },
                                    );
                                  },
                                ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBarWidget(
        currentIndex: 1,
        onTap: _open,
      ),
    );
  }
}

class _EmptyMenu extends StatelessWidget {
  const _EmptyMenu();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 40, color: Color(0xFFB7A89D)),
          SizedBox(height: 10),
          Text('No dishes match your search.'),
        ],
      ),
    );
  }
}
