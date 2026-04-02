import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  bool firebaseInitialized = false;
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyDuy9JlSxXMiwcEQy-WTIs5DUFI9LHaVMc",
          appId: "1:98675435154:web:7ba2d618c426ee7327284b",
          messagingSenderId: "98675435154",
          projectId: "aura-notes-daf7b",
          authDomain: "aura-notes-daf7b.firebaseapp.com",
          storageBucket: "aura-notes-daf7b.firebasestorage.app",
          measurementId: "G-09XN5YBGZB",
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
    firebaseInitialized = true;
  } catch (e) {
    debugPrint('Firebase not initialized: $e');
  }

  final prefs = await SharedPreferences.getInstance();
  
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseInitializedProvider.overrideWithValue(firebaseInitialized),
      ],
      child: const AuraNotesApp(),
    ),
  );
}

class AuraNotesApp extends ConsumerWidget {
  const AuraNotesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Aura Notes',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
