import 'package:flutter/foundation.dart';

import 'package:app_1/features/store/domain/models/demo_models.dart';

class DemoStore extends ChangeNotifier {
  final Map<String, ({DemoProduct product, int quantity})> _cart = {};
  final List<DemoOrder> _orders = [];

  int _nextOrderNumber = 1001;

  List<DemoOrder> get orders => List.unmodifiable(_orders);
  Map<String, int> get cart => Map.unmodifiable({
    for (final entry in _cart.entries) entry.key: entry.value.quantity,
  });
  int get cartItemCount =>
      _cart.values.fold(0, (sum, line) => sum + line.quantity);

  double get cartTotal => _cart.values.fold(
    0,
    (sum, line) => sum + line.product.price * line.quantity,
  );

  List<({DemoProduct product, int quantity})> get cartLines =>
      List.unmodifiable(_cart.values);

  void addToCart(DemoProduct product) {
    final current = _cart[product.id];
    _cart[product.id] = (
      product: product,
      quantity: (current?.quantity ?? 0) + 1,
    );
    notifyListeners();
  }

  void decrementCart(String productId) {
    final line = _cart[productId];
    if (line == null) return;
    if (line.quantity <= 1) {
      _cart.remove(productId);
    } else {
      _cart[productId] = (product: line.product, quantity: line.quantity - 1);
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  DemoOrder? placeOrder({
    required String address,
    required String phone,
    required String paymentReference,
  }) {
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
      paymentReference: paymentReference,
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
