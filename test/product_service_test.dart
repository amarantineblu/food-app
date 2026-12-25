import 'dart:convert';
import 'dart:typed_data';

import 'package:app_1/core/network/api_client.dart';
import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/store/data/product_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('PHP product service performs authenticated CRUD requests', () async {
    final requests = <http.Request>[];
    final client = ApiClient(
      baseUrl: 'https://example.test/food_api/api',
      httpClient: MockClient((request) async {
        requests.add(request);
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'products': [
                {
                  'id': 7,
                  'name': 'Soup',
                  'description': 'Warm and fresh',
                  'category': 'Lunch',
                  'price': '12.50',
                  'image_url': 'https://example.test/soup.jpg',
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'DELETE') {
          return http.Response('', 204);
        }

        return http.Response(
          jsonEncode({
            'product': {
              'id': '8',
              'name': 'Salad',
              'description': 'Fresh greens',
              'category': 'Lunch',
              'price': 8.75,
              'image_url': 'https://example.test/salad.jpg',
            },
          }),
          200,
        );
      }),
    );
    final service = PhpProductService(
      apiClient: client,
      authService: const _FakeAuthService(),
    );

    final products = await service.getProducts();
    expect(products.single.id, '7');
    expect(products.single.price, 12.5);
    expect(products.single.image, 'https://example.test/soup.jpg');

    final created = await service.createProduct(
      name: 'Salad',
      description: 'Fresh greens',
      category: 'Lunch',
      price: 8.75,
      imageBytes: Uint8List.fromList([1, 2, 3]),
      imageFileName: 'salad.png',
    );
    expect(created.id, '8');

    await service.updateProduct(
      product: created.copyWith(name: 'Updated salad'),
    );
    await service.deleteProduct('8');

    expect(requests.map((request) => request.url.path), [
      '/food_api/api/products.php',
      '/food_api/api/products.php',
      '/food_api/api/products.php',
      '/food_api/api/products.php',
    ]);
    for (final request in requests.skip(1)) {
      expect(request.headers['Authorization'], 'Bearer test-token');
    }
    expect(requests[1].body, contains('name="name"'));
    expect(requests[1].body, contains('Salad'));
    expect(requests[1].body, contains('name="image"; filename="salad.png"'));
    expect(requests[2].body, contains('name="id"'));
    expect(requests[2].body, contains('\r\n\r\n8\r\n'));
    expect(requests[2].body, contains('name="_method"'));
    expect(requests[2].body, contains('PUT'));
    expect(requests[2].body, contains('Updated salad'));
    expect(requests.last.url.queryParameters['id'], '8');

    client.close();
  });

  test('PHP product service rejects an invalid products response', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test/api',
      httpClient: MockClient(
        (request) async => http.Response('{"success":true}', 200),
      ),
    );
    final service = PhpProductService(
      apiClient: client,
      authService: const _FakeAuthService(),
    );

    await expectLater(service.getProducts(), throwsA(isA<FormatException>()));
    client.close();
  });
}

class _FakeAuthService implements AuthService {
  const _FakeAuthService();

  @override
  AppUser? get currentUser => null;

  @override
  bool get isInitialized => true;

  @override
  Stream<AppUser?> get user => const Stream<AppUser?>.empty();

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getAccessToken() async => 'test-token';

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  void dispose() {}
}
