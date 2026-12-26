import 'dart:convert';

import 'package:http/http.dart' as http;

class PaystackCheckout {
  const PaystackCheckout({
    required this.authorizationUrl,
    required this.reference,
    required this.amountMinor,
    required this.currency,
  });

  final String authorizationUrl;
  final String reference;
  final int amountMinor;
  final String currency;
}

class PaystackVerification {
  const PaystackVerification({
    required this.paid,
    required this.reference,
    required this.amountMinor,
    required this.currency,
  });

  final bool paid;
  final String reference;
  final int amountMinor;
  final String currency;
}

class PaystackPaymentService {
  static const _apiBaseUrl = String.fromEnvironment('PAYSTACK_API_BASE_URL');

  Future<PaystackCheckout> initialize({
    required String accessToken,
    required String currency,
    required List<({String productId, int quantity})> items,
    required String deliveryAddress,
    required String phone,
  }) async {
    final response = await _post('initialize', accessToken, {
      'currency': currency,
      'delivery_address': deliveryAddress,
      'phone': phone,
      'items': [
        for (final item in items)
          {'product_id': item.productId, 'quantity': item.quantity},
      ],
    });
    final authorizationUrl = response['authorization_url'];
    final reference = response['reference'];
    final amountMinor = response['amount_minor'];
    final responseCurrency = response['currency'];
    if (authorizationUrl is! String ||
        reference is! String ||
        amountMinor is! num ||
        responseCurrency is! String) {
      throw const FormatException('Invalid payment initialization response.');
    }

    final uri = Uri.tryParse(authorizationUrl);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'checkout.paystack.com') {
      throw const FormatException('PHP API returned an invalid checkout URL.');
    }

    return PaystackCheckout(
      authorizationUrl: authorizationUrl,
      reference: reference,
      amountMinor: amountMinor.toInt(),
      currency: responseCurrency.toUpperCase(),
    );
  }

  Future<PaystackVerification> verify({
    required String accessToken,
    required String reference,
  }) async {
    final response = await _post('verify', accessToken, {
      'reference': reference,
    });
    final paid = response['paid'];
    final responseReference = response['reference'];
    final amountMinor = response['amount_minor'];
    final currency = response['currency'];
    if (paid is! bool ||
        responseReference is! String ||
        amountMinor is! num ||
        currency is! String) {
      throw const FormatException('Invalid payment verification response.');
    }

    return PaystackVerification(
      paid: paid,
      reference: responseReference,
      amountMinor: amountMinor.toInt(),
      currency: currency.toUpperCase(),
    );
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    String accessToken,
    Map<String, Object> body,
  ) async {
    if (_apiBaseUrl.trim().isEmpty) {
      throw StateError(
        'Set PAYSTACK_API_BASE_URL to your PHP payment API before checkout.',
      );
    }

    final baseUri = Uri.tryParse(_apiBaseUrl);
    if (baseUri == null || baseUri.scheme != 'https' || baseUri.host.isEmpty) {
      throw StateError('PAYSTACK_API_BASE_URL must be an HTTPS URL.');
    }
    final basePath = baseUri.path.replaceAll(RegExp(r'/+$'), '');
    final endpointUri = baseUri.replace(path: '$basePath/$endpoint');
    final response = await http
        .post(
          endpointUri,
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('PHP API returned an invalid response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        decoded['message'] is String
            ? decoded['message'] as String
            : 'Payment API request failed (${response.statusCode}).',
      );
    }
    return decoded;
  }
}
