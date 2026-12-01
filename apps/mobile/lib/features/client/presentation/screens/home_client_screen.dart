import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../shared/widgets/client_bottom_nav.dart';
import '../../../../../core/router/app_router.dart';
import 'package:go_router/go_router.dart';

import 'tabs/accueil_tab.dart';
import 'tabs/terrains_tab.dart';
import 'tabs/coach_tab.dart';
import 'tabs/tournois_tab.dart';
import 'tabs/historique_tab.dart';

class HomeClientScreen extends ConsumerStatefulWidget {
  const HomeClientScreen({super.key});

  @override
  ConsumerState<HomeClientScreen> createState() => _HomeClientScreenState();
}

class _HomeClientScreenState extends ConsumerState<HomeClientScreen> {
  ClientTab _currentTab = ClientTab.accueil;

  Widget _getScreen() {
    switch (_currentTab) {
      case ClientTab.terrains:
        return const TerrainsTab();
      case ClientTab.coach:
        return const CoachTab();
      // case ClientTab.tournois:
      //   return const TournoisTab();
      case ClientTab.historique:
        return const HistoriqueTab();
      default:
        return AccueilTab(
          onNavigateToTerrains: () =>
              setState(() => _currentTab = ClientTab.terrains),
          onNavigateToCoach: () =>
              setState(() => _currentTab = ClientTab.coach),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'Sport',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              'Hub',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            offset: const Offset(0, 50),
            icon: CircleAvatar(
              backgroundColor: AppColors.primary,
              radius: 18,
              child: Text(
                user?.prenom.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            itemBuilder: (_) => [
              // ── Header nom/email ─────────────────────────
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${user?.prenom ?? ''} ${user?.nom ?? ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(color: Color(0xFF3A3A3A), height: 1),
                  ],
                ),
              ),

              // ── Déconnexion ──────────────────────────────
              PopupMenuItem(
                onTap: () {
                  ref.read(authProvider.notifier).logout();
                  context.go(AppRoutes.login);
                },
                child: const Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.error, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Déconnexion',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _getScreen(),
      bottomNavigationBar: ClientBottomNav(
        currentTab: _currentTab,
        onTabSelected: (tab) => setState(() => _currentTab = tab),
      ),
    );
  }
}
