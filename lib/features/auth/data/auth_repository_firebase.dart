import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FlutterSecureStorage? storage})
    : _auth = auth ?? FirebaseAuth.instance,
      _storage = storage ?? const FlutterSecureStorage();

  static const _jwtStorageKey = 'jwt_token';

  final FirebaseAuth _auth;
  final FlutterSecureStorage _storage;

  @override
  Stream<String?> get authStateChanges =>
      _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<void> onAppStart({required bool rememberMe}) async {
    final user = _auth.currentUser;
    if (!rememberMe && user != null) {
      await signOut();
      return;
    }

    if (user != null) {
      await _storeToken(user, forceRefresh: true);
    } else {
      await _storage.delete(key: _jwtStorageKey);
    }
  }

  @override
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _storeToken(cred.user);
    } on FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error));
    }
  }

  @override
  Future<void> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _storeToken(cred.user);
    } on FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    await _storage.delete(key: _jwtStorageKey);
  }

  @override
  Future<String?> getJwtToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user != null) {
      final token = await user.getIdToken(forceRefresh);
      await _storeToken(user, providedToken: token);
      return token;
    }
    return await _storage.read(key: _jwtStorageKey);
  }

  @override
  String? get currentUserUid => _auth.currentUser?.uid;

  Future<void> _storeToken(
    User? user, {
    bool forceRefresh = false,
    String? providedToken,
  }) async {
    if (user != null) {
      final token = providedToken ?? await user.getIdToken(forceRefresh);
      if (token != null) {
        await _storage.write(key: _jwtStorageKey, value: token);
      }
    }
  }

  String _mapAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters long.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}
