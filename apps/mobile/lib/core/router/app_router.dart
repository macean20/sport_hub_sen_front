import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../services/api_helper.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/client/presentation/screens/home_client_screen.dart';
import '../../features/coach/presentation/screens/home_coach_screen.dart';
import '../../features/gestionnaire/presentation/screens/home_gestionnaire_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const homeClient = '/home/client';
  static const homeCoach = '/home/coach';
  static const homeGestionnaire = '/home/gestionnaire';
}

// Écoute les changements d'auth pour que GoRouter réévalue le redirect
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    ref.listen<UserModel?>(authProvider, (_, __) => notifyListeners());
  }
}

GoRouter createRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _AuthChangeNotifier(ref),
    
    redirect: (context, state) {
      final user = ref.read(authProvider);
      final isAuthenticated = user != null;
      final location = state.matchedLocation;

      final protectedRoutes = [
        AppRoutes.homeClient,
        AppRoutes.homeCoach,
        AppRoutes.homeGestionnaire,
      ];

      if (!isAuthenticated && protectedRoutes.contains(location)) {
        return AppRoutes.login;
      }

      if (isAuthenticated) {
        if (location == AppRoutes.login || location == AppRoutes.register) {
          return _getHomeRoute(user.role);
        }
        // Contrôle d'accès par rôle — empêche qu'un CLIENT accède à /home/coach
        if (location == AppRoutes.homeCoach && user.role != UserRole.COACH) {
          return _getHomeRoute(user.role);
        }
        if (location == AppRoutes.homeGestionnaire &&
            user.role != UserRole.GESTIONNAIRE) {
          return _getHomeRoute(user.role);
        }
        if (location == AppRoutes.homeClient &&
            user.role != UserRole.CLIENT) {
          return _getHomeRoute(user.role);
        }
      }

      return null;
    },

    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.homeClient,
        builder: (context, state) => const HomeClientScreen(),
      ),
      GoRoute(
        path: AppRoutes.homeCoach,
        builder: (context, state) => const HomeCoachScreen(),
      ),
      GoRoute(
        path: AppRoutes.homeGestionnaire,
        builder: (context, state) => const HomeGestionnaireScreen(),
      ),
    ],
  );
}

// Retourne la bonne route selon le rôle
String _getHomeRoute(UserRole role) {
  switch (role) {
    case UserRole.COACH:
      return AppRoutes.homeCoach;
    case UserRole.GESTIONNAIRE:
      return AppRoutes.homeGestionnaire;
    default:
      return AppRoutes.homeClient;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  ApiHelper.setUnauthorizedCallback(() {
    ref.read(authProvider.notifier).logout();
  });
  return createRouter(ref);
});
