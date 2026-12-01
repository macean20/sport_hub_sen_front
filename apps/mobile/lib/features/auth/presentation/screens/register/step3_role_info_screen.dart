import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';

class Step3RoleInfoScreen extends StatelessWidget {
  final String role;

  // Coach
  final TextEditingController tarifController;
  final TextEditingController descriptionController;
  final TextEditingController experienceController;
  final TextEditingController adresseSalleController;

  // Client
  final TextEditingController adresseController;
  final TextEditingController villeController;

  // Gestionnaire
  final TextEditingController matriculeController;

  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step3RoleInfoScreen({
    super.key,
    required this.role,
    required this.tarifController,
    required this.descriptionController,
    required this.experienceController,
    required this.adresseSalleController,
    required this.adresseController,
    required this.villeController,
    required this.matriculeController,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _title(),
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _subtitle(),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 32),

        ..._fields(),

        const Spacer(),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onBack,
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
                onPressed: onNext,
                child: const Text('Continuer'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _title() {
    switch (role) {
      case 'COACH':
        return 'Ton profil coach';
      case 'GESTIONNAIRE':
        return 'Ton profil gestionnaire';
      default:
        return 'Infos supplémentaires';
    }
  }

  String _subtitle() {
    switch (role) {
      case 'COACH':
        return 'Ces infos seront visibles par les clients';
      case 'GESTIONNAIRE':
        return 'Ces infos aident à valider ton compte';
      default:
        return 'Optionnel — tu peux compléter plus tard';
    }
  }

  List<Widget> _fields() {
    switch (role) {
      case 'COACH':
        return [
          TextField(
            controller: tarifController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'Tarif par séance (ex: 5000)',
              prefixIcon: Icon(
                Icons.attach_money,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: experienceController,
            decoration: const InputDecoration(
              hintText: 'Expérience (ex: 5 ans en football)',
              prefixIcon: Icon(
                Icons.workspace_premium_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Description (ex: Coach certifié FIFA...)',
              prefixIcon: Icon(
                Icons.edit_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: adresseSalleController,
            decoration: const InputDecoration(
              hintText: 'Adresse de ta salle (optionnel)',
              prefixIcon: Icon(
                Icons.location_on_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ];

      case 'GESTIONNAIRE':
        return [
          TextField(
            controller: matriculeController,
            decoration: const InputDecoration(
              hintText: 'Matricule (optionnel)',
              prefixIcon: Icon(
                Icons.badge_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Ton compte sera validé par un administrateur avant activation.',
                    style: TextStyle(color: AppColors.primary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ];

      default: // CLIENT
        return [
          TextField(
            controller: adresseController,
            decoration: const InputDecoration(
              hintText: 'Adresse (optionnel)',
              prefixIcon: Icon(
                Icons.home_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: villeController,
            decoration: const InputDecoration(
              hintText: 'Ville (optionnel)',
              prefixIcon: Icon(
                Icons.location_city_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ];
    }
  }
}
