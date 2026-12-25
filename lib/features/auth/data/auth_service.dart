
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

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
}

abstract class AuthService {
  Stream<AppUser?> get user;
  AppUser? get currentUser;

  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<String?> getIdToken();
  Future<void> signOut();
}

class PhpAuthService implements AuthService {
  PhpAuthService();

  static const String baseUrl =
      'http://10.0.2.2/food_api/api';

  AppUser? _currentUser;

  final StreamController<AppUser?> _userController =
  StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> get user => _userController.stream;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {

    try {
      debugPrint('STEP 1: Sending login request');

      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      debugPrint('STEP 2: Request completed');
      debugPrint('STATUS CODE: ${response.statusCode}');
      debugPrint('RAW RESPONSE: ${response.body}');

      final data = jsonDecode(response.body);

      debugPrint('STEP 3: JSON decoded');
      debugPrint('SUCCESS: ${data['success']}');
      debugPrint('MESSAGE: ${data['message']}');
      debugPrint('DATA TYPE: ${data['success'].runtimeType}');

      if (response.statusCode == 200 &&
          data['success'] == true) {

        debugPrint('STEP 4: Login successful');

        final userData = data['user'];

        _currentUser = AppUser(
          email: userData['email'],
          displayName: userData['full_name'],
          isAnonymous: false,
          isAdmin: userData['is_admin'] == true ||
              userData['is_admin'].toString() == '1',
        );

        _userController.add(_currentUser);

        return _currentUser!;
      }

      debugPrint('LOGIN FAILED: ${data['message']}');

      throw Exception(
        data['message'] ?? 'Unable to sign in',
      );

    } catch (e, stackTrace) {

      debugPrint('SIGN IN ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      rethrow;
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register.php'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 && data['success'] == true) {
      final userData = data['user'];

      _currentUser = AppUser(
        email: userData['email'],
        displayName: userData['full_name'],
        isAnonymous: false,
        isAdmin: false,
      );

      _userController.add(_currentUser);

      return _currentUser!;
    }

    throw Exception(
      data['message'] ?? 'Unable to register. Please try again.',
    );
  }

  @override
  Future<String?> getIdToken() async {
    // PHP token authentication has not been implemented yet.
    return null;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _userController.add(null);
  }
}
