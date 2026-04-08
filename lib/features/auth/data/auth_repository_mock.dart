import 'dart:async';
import '../domain/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  final _controller = StreamController<String?>.broadcast();
  String? _uid;

  MockAuthRepository() {
    // start unauthenticated
    _controller.add(null);
  }

  @override
  Stream<String?> get authStateChanges => _controller.stream;

  @override
  Future<void> onAppStart({required bool rememberMe}) async {
    if (!rememberMe) {
      await signOut();
    }
  }

  @override
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (password == 'password') {
      _uid = 'mock_user_123';
      _controller.add(_uid);
    } else {
      throw Exception('Invalid credentials (use password: "password")');
    }
  }

  @override
  Future<void> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    _uid = 'mock_user_123';
    _controller.add(_uid);
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _uid = null;
    _controller.add(null);
  }

  @override
  Future<String?> getJwtToken({bool forceRefresh = false}) async {
    return _uid != null ? 'mock_jwt_token' : null;
  }

  @override
  String? get currentUserUid => _uid;
}
