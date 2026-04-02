import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Stream<String?> get authStateChanges => _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    await _storeToken(cred.user);
  }

  @override
  Future<void> registerWithEmailAndPassword(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _storeToken(cred.user);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    await _storage.delete(key: 'jwt_token');
  }

  @override
  Future<String?> getJwtToken() async {
    final user = _auth.currentUser;
    if (user != null) {
      final token = await user.getIdToken(true); // silent refresh
      await _storeToken(user);
      return token;
    }
    return await _storage.read(key: 'jwt_token');
  }

  @override
  String? get currentUserUid => _auth.currentUser?.uid;

  Future<void> _storeToken(User? user) async {
    if (user != null) {
      final token = await user.getIdToken();
      if (token != null) {
        await _storage.write(key: 'jwt_token', value: token);
      }
    }
  }
}
