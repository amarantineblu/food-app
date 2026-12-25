import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/store/presentation/widgets/bottom_navigation_bar.dart';
import 'package:app_1/features/store/application/product_catalog_controller.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/widgets/store_product_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _background = Color(0xFFFFF9F4);
  static const _ink = Color(0xFF30241F);
  static const _muted = Color(0xFF8C7E75);
  static const _accent = Color(0xFFE87345);

  String _selectedCategory = 'All';

  void _open(String route) => Navigator.pushNamed(context, route);

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DemoStore>();
    final catalog = context.watch<ProductCatalogController>();
    final categories = [
      'All',
      ...catalog.products.map((item) => item.category).toSet(),
    ];
    final products =
        _selectedCategory == 'All'
            ? catalog.products
            : catalog.products
                .where((product) => product.category == _selectedCategory)
                .toList();
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        wide ? 36 : 20,
                        18,
                        wide ? 36 : 20,
                        32,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildHeader(store),
                          SizedBox(height: wide ? 38 : 28),
                          _buildHero(wide),
                          const SizedBox(height: 34),
                          _buildSectionTitle(
                            title: 'Find your next favorite',
                            subtitle: 'Fresh ideas for a good day.',
                            action: TextButton(
                              onPressed: () => _open('/all-food'),
                              child: const Text('Full menu'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 42,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              separatorBuilder:
                                  (context, index) => const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                final selected = _selectedCategory == category;
                                return ChoiceChip(
                                  label: Text(category),
                                  selected: selected,
                                  showCheckmark: false,
                                  onSelected: (_) {
                                    setState(
                                      () => _selectedCategory = category,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (catalog.isLoading)
                            const Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (catalog.errorMessage != null)
                            Center(
                              child: Column(
                                children: [
                                  Text(catalog.errorMessage!),
                                  TextButton(
                                    onPressed: catalog.loadProducts,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          else if (products.isNotEmpty)
                            LayoutBuilder(
                              builder: (context, gridConstraints) {
                                final columns =
                                    gridConstraints.maxWidth >= 1000
                                        ? 4
                                        : gridConstraints.maxWidth >= 650
                                        ? 3
                                        : 2;
                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: products.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        crossAxisSpacing: 14,
                                        mainAxisSpacing: 14,
                                        childAspectRatio:
                                            gridConstraints.maxWidth < 380
                                                ? 0.62
                                                : 0.72,
                                      ),
                                  itemBuilder: (context, index) {
                                    final product = products[index];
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
                                );
                              },
                            )
                          else
                            const Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(
                                child: Text('No products in this category.'),
                              ),
                            ),
                          const SizedBox(height: 18),
                          const Center(
                            child: Text(
                              'DEMO STORE · Cart and orders reset when the app closes',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _muted,
                                fontSize: 10,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavigationBarWidget(currentIndex: 0),
    );
  }

  Widget _buildHeader(DemoStore store) {
    return Row(
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              'assets/images/appetit_launcher_icon.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Appetit',
                style: TextStyle(
                  color: _ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'GOOD FOOD, GOOD MOOD',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _muted,
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Account',
          onPressed: () => _open('/account'),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _ink,
            side: const BorderSide(color: Color(0xFFF0E8E1)),
            fixedSize: const Size(40, 40),
          ),
          icon: const Icon(Icons.person_outline_rounded),
        ),
        const SizedBox(width: 4),
        _CartButton(count: store.cartItemCount, onTap: () => _open('/cart')),
      ],
    );
  }

  Widget _buildHero(bool wide) {
    final text = Padding(
      padding: EdgeInsets.all(wide ? 34 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'MADE FOR YOUR TABLE',
              style: TextStyle(
                color: _accent,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            wide
                ? 'A little joy,\nserved fresh.'
                : 'A little joy, served fresh.',
            style: TextStyle(
              color: _ink,
              fontSize: wide ? 38 : 29,
              height: 1.12,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 11),
          const Text(
            'Discover comforting favorites and bright new bites.',
            style: TextStyle(color: _muted, height: 1.5, fontSize: 13),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _open('/all-food'),
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: const Text('Explore the menu'),
          ),
        ],
      ),
    );

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: wide ? 1.35 : 1.8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/pexels-elevate-1267320.jpg',
              fit: BoxFit.cover,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0x55201814), Colors.transparent],
                ),
              ),
            ),
            const Positioned(
              left: 18,
              bottom: 17,
              child: Text(
                'A fresh start tastes good.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFF0E8E1)),
      ),
      child:
          wide
              ? Row(children: [Expanded(child: text), Expanded(child: image)])
              : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [text, image],
              ),
    );
  }

  Widget _buildSectionTitle({
    required String title,
    required String subtitle,
    required Widget action,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
        action,
      ],
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Open cart',
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF30241F),
        side: const BorderSide(color: Color(0xFFF0E8E1)),
        fixedSize: const Size(40, 40),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
