import 'package:firebase_auth/firebase_auth.dart' as firebase;

class AppUser {
  const AppUser({
    required this.email,
    required this.displayName,
    required this.isAnonymous,
  });

  final String? email;
  final String? displayName;
  final bool isAnonymous;
}

abstract class AuthService {
  Stream<AppUser?> get user;
  AppUser? get currentUser;

  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });
  Future<String?> getIdToken();
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({firebase.FirebaseAuth? auth}) : _providedAuth = auth;

  final firebase.FirebaseAuth? _providedAuth;
  firebase.FirebaseAuth get _auth =>
      _providedAuth ?? firebase.FirebaseAuth.instance;

  AppUser? _mapUser(firebase.User? user) {
    if (user == null) return null;
    return AppUser(
      email: user.email,
      displayName: user.displayName,
      isAnonymous: user.isAnonymous,
    );
  }

  @override
  Stream<AppUser?> get user => _auth.authStateChanges().map(_mapUser);

  @override
  AppUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _mapUser(credential.user)!;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final createdUser = credential.user!;
    await createdUser.updateDisplayName(name.trim());
    await createdUser.reload();
    return _mapUser(_auth.currentUser)!;
  }

  @override
  Future<String?> getIdToken() async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return user.getIdToken();
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
