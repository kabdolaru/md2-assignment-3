abstract class AuthRepository {
  Stream<String?> get authStateChanges;
  Future<void> signInWithEmailAndPassword(String email, String password);
  Future<void> registerWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<String?> getJwtToken();
  String? get currentUserUid;
}
