import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../widgets/gestionnaire_widgets.dart';

class GestionnaireDashboardTab extends StatelessWidget {
  final int terrainCount;
  final int creneauCount;
  final int reservationCount;
  final String revenuTotalLabel;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddTerrain;
  final VoidCallback onGoTerrains;
  final VoidCallback onGoCreneaux;
  final VoidCallback onGoReservations;
  final VoidCallback onGoPaiements;

  const GestionnaireDashboardTab({
    super.key,
    required this.terrainCount,
    required this.creneauCount,
    required this.reservationCount,
    required this.revenuTotalLabel,
    required this.onRefresh,
    required this.onAddTerrain,
    required this.onGoTerrains,
    required this.onGoCreneaux,
    required this.onGoReservations,
    required this.onGoPaiements,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          const Text(
            'Tableau de bord',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DashboardTile(
                  icon: Icons.stadium_outlined,
                  label: 'Terrains',
                  value: '$terrainCount',
                  onTap: onGoTerrains,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardTile(
                  icon: Icons.event_available_outlined,
                  label: 'Creneaux',
                  value: '$creneauCount',
                  onTap: onGoCreneaux,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DashboardTile(
                  icon: Icons.assignment_outlined,
                  label: 'Demandes',
                  value: '$reservationCount',
                  onTap: onGoReservations,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardTile(
                  icon: Icons.payments_outlined,
                  label: 'Revenus',
                  value: '$revenuTotalLabel FCFA',
                  onTap: onGoPaiements,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Actions rapides',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          QuickActionTile(
            icon: Icons.add_circle_outline,
            title: 'Ajouter un terrain',
            subtitle: 'Creer une nouvelle fiche terrain',
            onTap: onAddTerrain,
          ),
          const SizedBox(height: 10),
          QuickActionTile(
            icon: Icons.event_available_outlined,
            title: 'Gerer les disponibilites',
            subtitle: 'Ajouter ou consulter les creneaux',
            onTap: onGoCreneaux,
          ),
          const SizedBox(height: 10),
          QuickActionTile(
            icon: Icons.assignment_outlined,
            title: 'Voir les demandes clients',
            subtitle: 'Accepter ou refuser les reservations',
            onTap: onGoReservations,
          ),
        ],
      ),
    );
  }
}
