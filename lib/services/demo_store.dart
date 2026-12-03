import 'package:flutter/foundation.dart';

class DemoProduct {
  const DemoProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.image,
    this.imageBytes,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String image;
  final Uint8List? imageBytes;

  DemoProduct copyWith({
    String? name,
    String? description,
    String? category,
    double? price,
    String? image,
    Uint8List? imageBytes,
  }) {
    return DemoProduct(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      image: image ?? this.image,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }
}

class DemoUser {
  DemoUser({
    required this.name,
    required this.email,
    required this.role,
    this.isActive = true,
  });

  final String name;
  final String email;
  String role;
  bool isActive;
}

class DemoOrderLine {
  const DemoOrderLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final int quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;
}

class DemoOrder {
  DemoOrder({
    required this.number,
    required this.lines,
    required this.address,
    required this.phone,
    required this.createdAt,
    this.status = 'Pending payment (demo)',
  });

  final String number;
  final List<DemoOrderLine> lines;
  final String address;
  final String phone;
  final DateTime createdAt;
  String status;

  double get total => lines.fold(0, (sum, line) => sum + line.total);
}

class DemoStore extends ChangeNotifier {
  final List<DemoProduct> _products = [
    const DemoProduct(
      id: 'pasta',
      name: 'Roasted tomato pasta',
      description: 'Slow-roasted tomatoes, basil and parmesan.',
      category: 'Comfort',
      price: 14.50,
      image: 'assets/images/pexels-yente-van-eynde-1263034-2403391.jpg',
    ),
    const DemoProduct(
      id: 'garden',
      name: 'Garden crunch bowl',
      description: 'Seasonal greens, grains and lemon dressing.',
      category: 'Healthy',
      price: 12.00,
      image: 'assets/images/pexels-juanpphotoandvideo-1587830.jpg',
    ),
    const DemoProduct(
      id: 'brunch',
      name: 'Sunday brunch plate',
      description: 'A generous plate made for a slow morning.',
      category: 'Breakfast',
      price: 16.25,
      image: 'assets/images/pexels-elevate-1267320.jpg',
    ),
    const DemoProduct(
      id: 'treat',
      name: 'Little sweet treat',
      description: 'A freshly baked bite with a cup of coffee.',
      category: 'Dessert',
      price: 7.50,
      image: 'assets/images/pexels-cottonbro-3298637.jpg',
    ),
    const DemoProduct(
      id: 'table',
      name: 'The sharing table',
      description: 'A colorful selection to share with friends.',
      category: 'Popular',
      price: 19.00,
      image: 'assets/images/background_1.jpg',
    ),
    const DemoProduct(
      id: 'seasonal',
      name: 'Seasonal kitchen special',
      description: 'A chef-inspired special using what is in season.',
      category: 'Popular',
      price: 15.75,
      image: 'assets/images/pexels-cottonbro-3298637.jpg',
    ),
  ];

  final Map<String, int> _cart = {};
  final List<DemoOrder> _orders = [];
  final List<DemoUser> _users = [
    DemoUser(name: 'Appetit Admin', email: 'admin@appetit.demo', role: 'Admin'),
    DemoUser(
      name: 'Jamie Rivera',
      email: 'jamie@example.demo',
      role: 'Customer',
    ),
    DemoUser(
      name: 'Taylor Morgan',
      email: 'taylor@example.demo',
      role: 'Customer',
    ),
    DemoUser(name: 'Alex Kim', email: 'alex@example.demo', role: 'Customer'),
  ];
  int _nextProductId = 1;
  int _nextOrderNumber = 1001;

  List<DemoProduct> get products => List.unmodifiable(_products);
  List<DemoOrder> get orders => List.unmodifiable(_orders);
  List<DemoUser> get users => List.unmodifiable(_users);
  Map<String, int> get cart => Map.unmodifiable(_cart);
  int get cartItemCount =>
      _cart.values.fold(0, (sum, quantity) => sum + quantity);

  double get cartTotal => _cart.entries.fold(0, (sum, entry) {
    final product = _productById(entry.key);
    return sum + (product?.price ?? 0) * entry.value;
  });

  List<({DemoProduct product, int quantity})> get cartLines => [
    for (final entry in _cart.entries)
      if (_productById(entry.key) case final product?)
        (product: product, quantity: entry.value),
  ];

  DemoProduct? _productById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  void addToCart(DemoProduct product) {
    _cart.update(product.id, (quantity) => quantity + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void decrementCart(String productId) {
    final quantity = _cart[productId];
    if (quantity == null) return;
    if (quantity <= 1) {
      _cart.remove(productId);
    } else {
      _cart[productId] = quantity - 1;
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  String addProduct({
    required String name,
    required String description,
    required String category,
    required double price,
    required Uint8List? imageBytes,
  }) {
    final id = 'new-${_nextProductId++}';
    _products.insert(
      0,
      DemoProduct(
        id: id,
        name: name,
        description: description,
        category: category,
        price: price,
        image: '',
        imageBytes: imageBytes,
      ),
    );
    notifyListeners();
    return id;
  }

  void updateProduct(DemoProduct product) {
    final index = _products.indexWhere((item) => item.id == product.id);
    if (index < 0) return;
    _products[index] = product;
    notifyListeners();
  }

  void deleteProduct(String productId) {
    _products.removeWhere((product) => product.id == productId);
    _cart.remove(productId);
    notifyListeners();
  }

  void toggleUserActive(DemoUser user) {
    user.isActive = !user.isActive;
    notifyListeners();
  }

  void setUserRole(DemoUser user, String role) {
    user.role = role;
    notifyListeners();
  }

  DemoOrder? placeOrder({required String address, required String phone}) {
    if (_cart.isEmpty) return null;
    final order = DemoOrder(
      number: 'AP-${_nextOrderNumber++}',
      lines: [
        for (final line in cartLines)
          DemoOrderLine(
            name: line.product.name,
            quantity: line.quantity,
            unitPrice: line.product.price,
          ),
      ],
      address: address,
      phone: phone,
      createdAt: DateTime.now(),
    );
    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    return order;
  }

  void updateOrderStatus(DemoOrder order, String status) {
    order.status = status;
    notifyListeners();
  }
}
