import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/auth_repository.dart';
import '../data/auth_repository_firebase.dart';
import '../data/auth_repository_mock.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);
final firebaseInitializedProvider = Provider<bool>((ref) => false);
final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final mockAuthRepositoryProvider = Provider<MockAuthRepository>(
  (ref) => MockAuthRepository(),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final isFirebaseInitialized = ref.read(firebaseInitializedProvider);
  if (isFirebaseInitialized) {
    return FirebaseAuthRepository(storage: ref.read(secureStorageProvider));
  }
  return ref.read(mockAuthRepositoryProvider);
});

final authBootstrapProvider = FutureProvider<void>((ref) async {
  final prefs = ref.watch(sharedPreferencesProvider);
  final rememberMe = prefs.getBool('remember_me') ?? false;
  await ref.read(authRepositoryProvider).onAppStart(rememberMe: rememberMe);
});

final authStateChangesProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final authStateProvider = authStateChangesProvider;

class RememberMeNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool('remember_me') ?? false;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool('remember_me', value);
  }
}

final rememberMeProvider = NotifierProvider<RememberMeNotifier, bool>(
  () => RememberMeNotifier(),
);
