import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/auth_repository.dart';
import '../data/auth_repository_firebase.dart';
import '../data/auth_repository_mock.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());
final firebaseInitializedProvider = Provider<bool>((ref) => false);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final isFirebaseInitialized = ref.read(firebaseInitializedProvider);
  if (isFirebaseInitialized) {
    return FirebaseAuthRepository();
  } else {
    return MockAuthRepository();
  }
});

final authStateProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

class RememberMeNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool('remember_me') ?? false;
  }
  void set(bool value) => state = value;
}

final rememberMeProvider = NotifierProvider<RememberMeNotifier, bool>(() => RememberMeNotifier());
