import 'package:flutter/material.dart';

import '../../../../../core/models/terrain_model.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../widgets/gestionnaire_widgets.dart';

class GestionnaireTerrainsTab extends StatelessWidget {
  final List<TerrainModel> terrains;
  final bool isLoading;
  final int? deletingTerrainId;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddTerrain;
  final void Function(TerrainModel terrain) onEditTerrain;
  final void Function(TerrainModel terrain) onDeleteTerrain;
  final void Function(TerrainModel terrain) onManageCreneaux;

  const GestionnaireTerrainsTab({
    super.key,
    required this.terrains,
    required this.isLoading,
    required this.deletingTerrainId,
    required this.onRefresh,
    required this.onAddTerrain,
    required this.onEditTerrain,
    required this.onDeleteTerrain,
    required this.onManageCreneaux,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && terrains.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          SectionTitle(
            title: 'Mes terrains',
            actionLabel: 'Ajouter',
            icon: Icons.add,
            onAction: onAddTerrain,
          ),
          const SizedBox(height: 14),
          if (terrains.isEmpty)
            const EmptyState(
              icon: Icons.stadium_outlined,
              title: 'Aucun terrain',
              message: 'Ajoute ton premier terrain pour ouvrir des creneaux.',
            )
          else
            ...terrains.map(_buildTerrainCard),
        ],
      ),
    );
  }

  Widget _buildTerrainCard(TerrainModel terrain) {
    final deleting = deletingTerrainId == terrain.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TerrainImage(
                imageUrl: terrain.imageUrl,
                width: 56,
                height: 56,
                borderRadius: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      terrain.nom,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            terrain.localisation,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A3A2A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  terrain.type,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (terrain.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              terrain.description,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${terrain.prixHeure.toInt()} FCFA/h',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => onManageCreneaux(terrain),
                icon: const Icon(Icons.event_available_outlined, size: 18),
                label: const Text('Creneaux'),
              ),
              IconButton(
                tooltip: 'Modifier',
                onPressed: deleting ? null : () => onEditTerrain(terrain),
                icon: const Icon(Icons.edit_outlined),
                color: AppColors.primary,
              ),
              IconButton(
                tooltip: 'Supprimer',
                onPressed: deleting ? null : () => onDeleteTerrain(terrain),
                icon: deleting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_outline),
                color: AppColors.error,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
