import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:app_1/core/network/api_client.dart';

class AppUser {
  const AppUser({
    required this.email,
    required this.displayName,
    required this.isAnonymous,
    required this.isAdmin,
  });

  final String? email;
  final String? displayName;
  final bool isAnonymous;
  final bool isAdmin;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final email = json['email'];
    final displayName =
        json['full_name'] ?? json['name'] ?? json['display_name'];
    final adminValue = json['is_admin'] ?? json['isAdmin'] ?? json['role'];
    return AppUser(
      email: email is String ? email : null,
      displayName: displayName is String ? displayName : null,
      isAnonymous: false,
      isAdmin:
          adminValue == true ||
          adminValue == 1 ||
          adminValue == '1' ||
          (adminValue is String && adminValue.toLowerCase() == 'admin'),
    );
  }

  Map<String, Object?> toJson() => {
    'email': email,
    'display_name': displayName,
    'is_admin': isAdmin,
  };
}

abstract class AuthService {
  Stream<AppUser?> get user;
  AppUser? get currentUser;
  bool get isInitialized;

  Future<void> initialize();
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });
  Future<String?> getAccessToken();
  Future<void> signOut();
  void dispose();
}

class PhpAuthService implements AuthService {
  PhpAuthService({required ApiClient apiClient, FlutterSecureStorage? storage})
    : _apiClient = apiClient,
      _storage = storage ?? const FlutterSecureStorage();

  static const _sessionKey = 'appetit.auth.session';

  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;
  final StreamController<AppUser?> _userController =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser;
  String? _accessToken;
  Future<void>? _initialization;
  bool _isInitialized = false;

  @override
  Stream<AppUser?> get user => _userController.stream;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  bool get isInitialized => _isInitialized;

  @override
  Future<void> initialize() async {
    try {
      await (_initialization ??= _restoreSession());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> _restoreSession() async {
    final storedSession = await _storage.read(key: _sessionKey);
    if (storedSession != null) {
      try {
        final decoded = jsonDecode(storedSession);
        if (decoded is Map &&
            decoded['access_token'] is String &&
            (decoded['access_token'] as String).isNotEmpty &&
            decoded['user'] is Map) {
          _accessToken = decoded['access_token'] as String;
          _currentUser = AppUser.fromJson(
            Map<String, dynamic>.from(decoded['user'] as Map),
          );
        } else {
          await _storage.delete(key: _sessionKey);
        }
      } on FormatException {
        await _storage.delete(key: _sessionKey);
      }
    }
    _isInitialized = true;
    _userController.add(_currentUser);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/login.php',
      body: {'email': email.trim(), 'password': password},
    );
    return _saveSession(response);
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/register.php',
      body: {'name': name.trim(), 'email': email.trim(), 'password': password},
    );
    return _saveSession(response);
  }

  Future<AppUser> _saveSession(Map<String, dynamic> response) async {
    final token = response['access_token'] ?? response['token'];
    final userData = response['user'];
    if (token is! String || token.isEmpty || userData is! Map) {
      throw const FormatException(
        'PHP auth response must include an access token and user object.',
      );
    }

    final user = AppUser.fromJson(Map<String, dynamic>.from(userData));
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode({'access_token': token, 'user': user.toJson()}),
    );
    _accessToken = token;
    _currentUser = user;
    _isInitialized = true;
    _userController.add(user);
    return user;
  }

  @override
  Future<String?> getAccessToken() async {
    await initialize();
    return _accessToken;
  }

  @override
  Future<void> signOut() async {
    await _storage.delete(key: _sessionKey);
    _accessToken = null;
    _currentUser = null;
    _userController.add(null);
  }

  @override
  void dispose() {
    _userController.close();
  }
}
