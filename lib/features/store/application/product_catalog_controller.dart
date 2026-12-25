import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'package:app_1/features/store/data/product_service.dart';
import 'package:app_1/features/store/domain/models/demo_models.dart';

class ProductCatalogController extends ChangeNotifier {
  ProductCatalogController({required ProductService productService})
    : _productService = productService;

  final ProductService _productService;
  List<DemoProduct> _products = const [];
  bool _isLoading = true;
  String? _errorMessage;

  List<DemoProduct> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _products = await _productService.getProducts();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createProduct({
    required String name,
    required String description,
    required String category,
    required double price,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final product = await _productService.createProduct(
      name: name,
      description: description,
      category: category,
      price: price,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    _products = [product, ..._products];
    notifyListeners();
  }

  Future<void> updateProduct({
    required DemoProduct product,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final updatedProduct = await _productService.updateProduct(
      product: product,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    final index = _products.indexWhere((item) => item.id == updatedProduct.id);
    if (index >= 0) {
      _products = [
        ..._products.take(index),
        updatedProduct,
        ..._products.skip(index + 1),
      ];
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId) async {
    await _productService.deleteProduct(productId);
    _products = _products.where((product) => product.id != productId).toList();
    notifyListeners();
  }
}
