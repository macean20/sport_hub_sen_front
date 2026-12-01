import 'package:flutter/material.dart';

import '../../../../../core/models/disponibilite_model.dart';
import '../../../../../core/models/terrain_model.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../widgets/gestionnaire_widgets.dart';

class GestionnaireDisponibilitesTab extends StatelessWidget {
  final Map<String, String> jours;
  final List<TerrainModel> terrains;
  final TerrainModel? selectedTerrain;
  final List<DisponibiliteModel> disponibilites;
  final bool isLoading;
  final bool isSaving;
  final int? updatingDisponibiliteId;
  final String selectedJour;
  final DateTime dateDebut;
  final DateTime dateFin;
  final TimeOfDay heureDebut;
  final TimeOfDay heureFin;
  final Future<void> Function() onRefresh;
  final void Function(TerrainModel terrain) onSelectTerrain;
  final void Function(String jour) onSelectJour;
  final VoidCallback onPickDateDebut;
  final VoidCallback onPickDateFin;
  final VoidCallback onPickHeureDebut;
  final VoidCallback onPickHeureFin;
  final VoidCallback onAddDisponibilite;
  final void Function(DisponibiliteModel disponibilite) onToggleDisponibilite;

  const GestionnaireDisponibilitesTab({
    super.key,
    required this.jours,
    required this.terrains,
    required this.selectedTerrain,
    required this.disponibilites,
    required this.isLoading,
    required this.isSaving,
    required this.updatingDisponibiliteId,
    required this.selectedJour,
    required this.dateDebut,
    required this.dateFin,
    required this.heureDebut,
    required this.heureFin,
    required this.onRefresh,
    required this.onSelectTerrain,
    required this.onSelectJour,
    required this.onPickDateDebut,
    required this.onPickDateFin,
    required this.onPickHeureDebut,
    required this.onPickHeureFin,
    required this.onAddDisponibilite,
    required this.onToggleDisponibilite,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          SectionTitle(
            title: 'Disponibilites',
            actionLabel: 'Actualiser',
            icon: Icons.refresh,
            onAction: onRefresh,
          ),
          const SizedBox(height: 14),
          _buildTerrainPicker(),
          const SizedBox(height: 16),
          if (selectedTerrain == null)
            const EmptyState(
              icon: Icons.stadium_outlined,
              title: 'Aucun terrain selectionne',
              message:
                  'Cree ou selectionne un terrain pour ajouter des horaires.',
            )
          else ...[
            _buildDisponibiliteForm(),
            const SizedBox(height: 18),
            _buildDisponibilitesList(),
          ],
        ],
      ),
    );
  }

  Widget _buildTerrainPicker() {
    return DropdownButtonFormField<int>(
      initialValue: selectedTerrain?.id,
      isExpanded: true,
      dropdownColor: Colors.white,
      style: const TextStyle(color: Colors.black87),
      decoration: _inputDecoration('Terrain', Icons.stadium_outlined),
      items: terrains
          .map(
            (terrain) => DropdownMenuItem<int>(
              value: terrain.id,
              child: Text(
                terrain.nom,
                style: const TextStyle(color: Colors.black87),
              ),
            ),
          )
          .toList(),
      onChanged: (id) {
        if (id == null) return;
        final terrain = terrains.firstWhere((item) => item.id == id);
        onSelectTerrain(terrain);
      },
    );
  }

  Widget _buildDisponibiliteForm() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nouveau creneau',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: selectedJour,
            isExpanded: true,
            dropdownColor: Colors.white,
            style: const TextStyle(color: Colors.black87),
            decoration: _inputDecoration('Jour', Icons.calendar_month_outlined),
            items: jours.entries
                .map(
                  (entry) => DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(
                      entry.value,
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onSelectJour(value);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PickerTile(
                  label: 'Debut',
                  value: _formatDateLabel(dateDebut),
                  icon: Icons.date_range,
                  onTap: onPickDateDebut,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PickerTile(
                  label: 'Fin',
                  value: _formatDateLabel(dateFin),
                  icon: Icons.event,
                  onTap: onPickDateFin,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PickerTile(
                  label: 'Ouverture',
                  value: _formatTime(heureDebut).substring(0, 5),
                  icon: Icons.schedule,
                  onTap: onPickHeureDebut,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PickerTile(
                  label: 'Fermeture',
                  value: _formatTime(heureFin).substring(0, 5),
                  icon: Icons.schedule_outlined,
                  onTap: onPickHeureFin,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : onAddDisponibilite,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.add),
              label: const Text('Ajouter la disponibilite'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisponibilitesList() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (disponibilites.isEmpty) {
      return const EmptyState(
        icon: Icons.event_busy,
        title: 'Aucun creneau',
        message: 'Ajoute les horaires de disponibilite de ce terrain.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Creneaux configures',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 10),
        ...disponibilites.map(_buildDisponibiliteCard),
      ],
    );
  }

  Widget _buildDisponibiliteCard(DisponibiliteModel disponibilite) {
    final isDisponible = disponibilite.statut == 'DISPONIBLE';
    final isUpdating = updatingDisponibiliteId == disponibilite.id;
    final nextLabel = isDisponible
        ? 'Marquer indisponible'
        : 'Marquer disponible';
    final statusColor = isDisponible ? AppColors.success : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isDisponible ? Icons.event_available : Icons.event_busy,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jours[disponibilite.jourSemaine] ??
                          disponibilite.jourSemaine,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${disponibilite.dateDebut} au ${disponibilite.dateFin}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_formatApiTime(disponibilite.heureDebut)} - ${_formatApiTime(disponibilite.heureFin)}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DisponibiliteStatusBadge(statut: disponibilite.statut),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isUpdating
                  ? null
                  : () => onToggleDisponibilite(disponibilite),
              icon: isUpdating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(isDisponible ? Icons.visibility_off : Icons.check),
              label: Text(nextLabel),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600),
      floatingLabelStyle: const TextStyle(color: AppColors.primary),
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  String _formatDateLabel(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }

  String _formatApiTime(String value) {
    if (value.length < 5) return value;
    return value.substring(0, 5);
  }
}
