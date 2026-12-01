import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/coach_bottom_sheet.dart';
import 'tabs/accueil_coach_tab.dart';
import 'tabs/disponibilites_tab.dart';
import 'tabs/paiements_tab.dart';
import 'tabs/profil_coach_tab.dart';
import 'tabs/reservations_tab.dart';

class HomeCoachScreen extends ConsumerStatefulWidget {
  const HomeCoachScreen({super.key});

  @override
  ConsumerState<HomeCoachScreen> createState() => _HomeCoachScreenState();
}

class _HomeCoachScreenState extends ConsumerState<HomeCoachScreen> {
  CoachTab _currentTab = CoachTab.accueil;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Widget _getScreen() {
    switch (_currentTab) {
      case CoachTab.disponibilites:
        return const DisponibilitesCoachTab();
      case CoachTab.paiements:
        return const PaiementsCoachTab();
      case CoachTab.reservations:
        return const ReservationsCoachTab();
      case CoachTab.profil:
        return const ProfilCoachTab();
      default:
        return const AccueilCoachTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,

      // ── Drawer ────────────────────────────────────────────
      drawer: Drawer(
        backgroundColor: AppColors.surface,
        child: SafeArea(
          child: Column(
            children: [
              // Header profil
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                color: AppColors.background,
                child: Column(
                  children: [
                    // Avatar avec photo si disponible
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.primary,
                      backgroundImage:
                          user?.imageUrl != null && user!.imageUrl!.isNotEmpty
                          ? NetworkImage(user.imageUrl!)
                          : null,
                      child: user?.imageUrl == null || user!.imageUrl!.isEmpty
                          ? Text(
                              user?.prenom.substring(0, 1).toUpperCase() ?? 'C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${user?.prenom ?? ''} ${user?.nom ?? ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Coach',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Mon profil
              _drawerItem(
                icon: Icons.person_outline,
                label: 'Mon profil',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentTab = CoachTab.profil);
                },
              ),

              const Spacer(),
              const Divider(color: Color(0xFF3A3A3A)),

              // Déconnexion
              _drawerItem(
                icon: Icons.logout,
                label: 'Se déconnecter',
                color: AppColors.error,
                onTap: () {
                  Navigator.pop(context);
                  ref.read(authProvider.notifier).logout();
                  context.go(AppRoutes.login);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),

      // ── AppBar ─────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white, size: 26),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),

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
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: AppColors.primary,
              radius: 18,
              backgroundImage:
                  user?.imageUrl != null && user!.imageUrl!.isNotEmpty
                  ? NetworkImage(user.imageUrl!)
                  : null,
              child: user?.imageUrl == null || user!.imageUrl!.isEmpty
                  ? Text(
                      user?.prenom.substring(0, 1).toUpperCase() ?? 'C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),

      body: _getScreen(),

      bottomNavigationBar: CoachBottomNav(
        currentTab: _currentTab,
        onTabSelected: (tab) => setState(() => _currentTab = tab),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      horizontalTitleGap: 8,
    );
  }
}
