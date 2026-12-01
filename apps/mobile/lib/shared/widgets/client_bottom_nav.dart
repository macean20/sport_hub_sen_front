import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// Les 5 onglets du client — on utilise un enum pour éviter les erreurs
enum ClientTab { accueil, terrains, coach, tournois, historique }

class ClientBottomNav extends StatelessWidget {
  // L'onglet actuellement sélectionné
  final ClientTab currentTab;
  // La fonction appelée quand on clique sur un onglet
  final Function(ClientTab) onTabSelected;

  const ClientBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  // ===================================================================
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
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
                tab: ClientTab.accueil,
              ),
              _navItem(
                icon: Icons.stadium_outlined,
                iconSelected: Icons.stadium,
                label: 'Terrains',
                tab: ClientTab.terrains,
              ),
              _navItem(
                icon: Icons.sports_outlined,
                iconSelected: Icons.sports,
                label: 'Coach',
                tab: ClientTab.coach,
              ),
              // _navItem(
              //   icon: Icons.emoji_events_outlined,
              //   iconSelected: Icons.emoji_events,
              //   label: 'Tournois',
              //   tab: ClientTab.tournois,
              // ),
              _navItem(
                icon: Icons.history_outlined,
                iconSelected: Icons.history,
                label: 'Historique',
                tab: ClientTab.historique,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Chaque item de la barre de navigation
  Widget _navItem({
    required IconData icon,
    required IconData iconSelected,
    required String label,
    required ClientTab tab,
  }) {
    final isSelected = currentTab == tab;

    return GestureDetector(
      onTap: () => onTabSelected(tab),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Indicateur orange au-dessus si sélectionné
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
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
