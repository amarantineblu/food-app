import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _httpClient = httpClient ?? http.Client(),
      _baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_BASE_URL',
            // defaultValue: 'http://10.0.2.2/food_api/api',
            defaultValue: 'https://appetit.freehosting.dev/food_api/api/',
          );

  static const _timeout = Duration(seconds: 30);

  final http.Client _httpClient;
  final String _baseUrl;

  Future<Map<String, dynamic>> get(
    String path, {
    String? accessToken,
    Map<String, String>? queryParameters,
  }) async {
    final response = await _httpClient
        .get(
          _uri(path, queryParameters: queryParameters),
          headers: _headers(accessToken: accessToken),
        )
        .timeout(_timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    String? accessToken,
    Map<String, Object?>? body,
  }) async {
    final response = await _httpClient
        .post(
          _uri(path),
          headers: _headers(
            accessToken: accessToken,
            contentType: 'application/json',
          ),
          body: jsonEncode(body ?? const <String, Object?>{}),
        )
        .timeout(_timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    required String accessToken,
    Map<String, String>? queryParameters,
  }) async {
    final response = await _httpClient
        .delete(
          _uri(path, queryParameters: queryParameters),
          headers: _headers(accessToken: accessToken),
        )
        .timeout(_timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String accessToken,
    required Map<String, String> fields,
    List<int>? imageBytes,
    String? imageFileName,
    Map<String, String>? queryParameters,
  }) async {
    final request =
        http.MultipartRequest(
            'POST',
            _uri(path, queryParameters: queryParameters),
          )
          ..headers.addAll(_headers(accessToken: accessToken))
          ..fields.addAll(fields);
    if (imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageFileName ?? 'product-image.jpg',
        ),
      );
    }

    final streamedResponse = await _httpClient.send(request).timeout(_timeout);
    return _decode(await http.Response.fromStream(streamedResponse));
  }

  Uri _uri(String path, {Map<String, String>? queryParameters}) {
    final baseUri = Uri.tryParse(_baseUrl.trim());
    if (baseUri == null ||
        !{'http', 'https'}.contains(baseUri.scheme) ||
        baseUri.host.isEmpty) {
      throw StateError(
        'Set API_BASE_URL to your PHP API URL before using the app.',
      );
    }

    final basePath = baseUri.path.replaceAll(RegExp(r'/+$'), '');
    final endpointPath = path.replaceFirst(RegExp(r'^/+'), '');
    final uri = baseUri.replace(path: '$basePath/$endpointPath');
    return queryParameters == null
        ? uri
        : uri.replace(queryParameters: queryParameters);
  }

  Map<String, String> _headers({String? accessToken, String? contentType}) => {
    'Accept': 'application/json',
    if (contentType != null) 'Content-Type': contentType,
    if (accessToken != null && accessToken.isNotEmpty)
      'Authorization': 'Bearer $accessToken',
  };

  Map<String, dynamic> _decode(http.Response response) {
    if (response.body.trim().isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return <String, dynamic>{};
      }
      throw ApiException(
        'PHP API request failed (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw FormatException(
        'PHP API returned invalid JSON (HTTP ${response.statusCode}).',
      );
    }

    if (decoded is! Map) {
      throw const FormatException('PHP API response must be a JSON object.');
    }
    final data = Map<String, dynamic>.from(decoded);
    final success = data['success'];
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        success == false) {
      final message = data['message'];
      throw ApiException(
        message is String && message.isNotEmpty
            ? message
            : 'PHP API request failed (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
    return data;
  }

  void close() => _httpClient.close();
}
