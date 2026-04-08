abstract class AuthRepository {
  Stream<String?> get authStateChanges;
  Future<void> onAppStart({required bool rememberMe});
  Future<void> signInWithEmailAndPassword(String email, String password);
  Future<void> registerWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<String?> getJwtToken({bool forceRefresh = false});
  String? get currentUserUid;
}
