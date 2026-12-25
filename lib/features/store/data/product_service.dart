import 'dart:typed_data';

import 'package:app_1/core/network/api_client.dart';
import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/store/domain/models/demo_models.dart';

abstract class ProductService {
  Future<List<DemoProduct>> getProducts();
  Future<DemoProduct> createProduct({
    required String name,
    required String description,
    required String category,
    required double price,
    Uint8List? imageBytes,
    String? imageFileName,
  });
  Future<DemoProduct> updateProduct({
    required DemoProduct product,
    Uint8List? imageBytes,
    String? imageFileName,
  });
  Future<void> deleteProduct(String productId);
}

class PhpProductService implements ProductService {
  PhpProductService({
    required ApiClient apiClient,
    required AuthService authService,
  }) : _apiClient = apiClient,
       _authService = authService;

  final ApiClient _apiClient;
  final AuthService _authService;

  @override
  Future<List<DemoProduct>> getProducts() async {
    final response = await _apiClient.get('/products');
    final products = response['products'];
    if (products is! List) {
      throw const FormatException(
        'PHP products response must include a products array.',
      );
    }
    return products
        .map((item) {
          if (item is! Map) {
            throw const FormatException(
              'Product entries must be JSON objects.',
            );
          }
          return DemoProduct.fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);
  }

  @override
  Future<DemoProduct> createProduct({
    required String name,
    required String description,
    required String category,
    required double price,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final response = await _apiClient.postMultipart(
      '/products',
      accessToken: await _requiredAccessToken(),
      fields: {
        'name': name,
        'description': description,
        'category': category,
        'price': price.toStringAsFixed(2),
      },
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    return _parseProduct(response);
  }

  @override
  Future<DemoProduct> updateProduct({
    required DemoProduct product,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final response = await _apiClient.postMultipart(
      '/products/${Uri.encodeComponent(product.id)}',
      accessToken: await _requiredAccessToken(),
      fields: {
        '_method': 'PUT',
        'name': product.name,
        'description': product.description,
        'category': product.category,
        'price': product.price.toStringAsFixed(2),
      },
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    return _parseProduct(response);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _apiClient.delete(
      '/products/${Uri.encodeComponent(productId)}',
      accessToken: await _requiredAccessToken(),
    );
  }

  Future<String> _requiredAccessToken() async {
    final token = await _authService.getAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sign in as an administrator to manage products.');
    }
    return token;
  }

  DemoProduct _parseProduct(Map<String, dynamic> response) {
    final product = response['product'];
    if (product is! Map) {
      throw const FormatException(
        'PHP product response must include a product object.',
      );
    }
    return DemoProduct.fromJson(Map<String, dynamic>.from(product));
  }
}
