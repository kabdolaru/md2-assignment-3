import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/notes/presentation/home_screen.dart';
import '../../features/notes/presentation/note_editor_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final bootstrapState = ref.watch(authBootstrapProvider);
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isBootstrapping = bootstrapState.isLoading;
      final isAuth = authState.value != null;
      final isSplash = state.uri.path == '/splash';
      final isLoggingIn =
          state.uri.path == '/login' || state.uri.path == '/register';

      if (isBootstrapping || authState.isLoading) {
        return isSplash ? null : '/splash';
      }

      if (bootstrapState.hasError) {
        return isSplash ? null : '/login';
      }

      if (isSplash) {
        return isAuth ? '/home' : '/login';
      }

      if (isLoggingIn) {
        return isAuth ? '/home' : null;
      }

      if (!isAuth) {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'editor',
            builder: (context, state) {
              final noteId = state.uri.queryParameters['id'];
              return NoteEditorScreen(noteId: noteId);
            },
          ),
          GoRoute(
            path: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
