import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';

class Step4ConfirmScreen extends StatelessWidget {
  final String role;
  final String nom;
  final String prenom;
  final String email;
  final String telephone;
  final String? tarif;
  final String? experience;
  final String? ville;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onSubmit;
  final VoidCallback onBack;

  const Step4ConfirmScreen({
    super.key,
    required this.role,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.telephone,
    this.tarif,
    this.experience,
    this.ville,
    required this.isLoading,
    this.errorMessage,
    required this.onSubmit,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Confirmation',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Vérifie tes informations avant de créer ton compte',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 32),

        // Carte récap
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _roleChip(),
              const SizedBox(height: 20),
              _infoRow(Icons.person_outline, 'Nom complet', '$prenom $nom'),
              const Divider(color: Colors.white10, height: 24),
              _infoRow(Icons.email_outlined, 'Email', email),
              const Divider(color: Colors.white10, height: 24),
              _infoRow(Icons.phone_outlined, 'Téléphone', telephone),
              if (role == 'COACH' && tarif != null && tarif!.isNotEmpty) ...[
                const Divider(color: Colors.white10, height: 24),
                _infoRow(Icons.attach_money, 'Tarif/séance', '$tarif FCFA'),
              ],
              if (role == 'COACH' &&
                  experience != null &&
                  experience!.isNotEmpty) ...[
                const Divider(color: Colors.white10, height: 24),
                _infoRow(
                  Icons.workspace_premium_outlined,
                  'Expérience',
                  experience!,
                ),
              ],
              if (role == 'CLIENT' && ville != null && ville!.isNotEmpty) ...[
                const Divider(color: Colors.white10, height: 24),
                _infoRow(Icons.location_city_outlined, 'Ville', ville!),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (errorMessage != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

        const Spacer(),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : onBack,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.textSecondary),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retour'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: isLoading ? null : onSubmit,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Créer mon compte'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _roleChip() {
    final (label, icon) = switch (role) {
      'COACH' => ('Coach', Icons.sports),
      'GESTIONNAIRE' => ('Gestionnaire', Icons.stadium),
      _ => ('Client', Icons.sports_basketball),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 18),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
