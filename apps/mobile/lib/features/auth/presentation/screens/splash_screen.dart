import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/router/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final user = await ref.read(authProvider.notifier).restoreSession();
    if (!mounted) return;

    if (user != null) {
      context.go(_roleRoute(user.role));
    } else {
      context.go(AppRoutes.login);
    }
  }

  String _roleRoute(UserRole role) {
    switch (role) {
      case UserRole.COACH:
        return AppRoutes.homeCoach;
      case UserRole.GESTIONNAIRE:
        return AppRoutes.homeGestionnaire;
      default:
        return AppRoutes.homeClient;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/sporthub_logo.png',
              width: 180,
              height: 180,
            ),
            const SizedBox(height: 16),
            const Text(
              'SportHub',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Réservez, gérez et profitez',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
