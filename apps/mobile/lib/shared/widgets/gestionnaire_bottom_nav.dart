import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

enum GestionnaireTab { accueil, terrains, creneaux, reservations, paiements }

class GestionnaireBottomNav extends StatelessWidget {
  final GestionnaireTab currentTab;
  final void Function(GestionnaireTab) onTabSelected;

  const GestionnaireBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(
                icon: Icons.home_outlined,
                iconSelected: Icons.home,
                label: 'Accueil',
                tab: GestionnaireTab.accueil,
              ),
              _navItem(
                icon: Icons.stadium_outlined,
                iconSelected: Icons.stadium,
                label: 'Terrains',
                tab: GestionnaireTab.terrains,
              ),
              _navItem(
                icon: Icons.event_available_outlined,
                iconSelected: Icons.event_available,
                label: 'Creneaux',
                tab: GestionnaireTab.creneaux,
              ),
              _navItem(
                icon: Icons.assignment_outlined,
                iconSelected: Icons.assignment,
                label: 'Reserv.',
                tab: GestionnaireTab.reservations,
              ),
              _navItem(
                icon: Icons.payments_outlined,
                iconSelected: Icons.payments,
                label: 'Paiements',
                tab: GestionnaireTab.paiements,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required IconData iconSelected,
    required String label,
    required GestionnaireTab tab,
  }) {
    final isSelected = currentTab == tab;

    return GestureDetector(
      onTap: () => onTabSelected(tab),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: isSelected ? 20 : 0,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Icon(
              isSelected ? iconSelected : icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: 23,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
