// import 'package:flutter/material.dart';
// import '../../../../../core/theme/app_theme.dart';

// class Step1RoleScreen extends StatelessWidget {
//   final String? selectedRole;
//   final Function(String) onRoleSelected;
//   final VoidCallback onNext;

//   const Step1RoleScreen({
//     super.key,
//     required this.selectedRole,
//     required this.onRoleSelected,
//     required this.onNext,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Je suis un...',
//           style: TextStyle(
//             fontSize: 28,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         const SizedBox(height: 8),
//         const Text(
//           'Choisis ton profil pour commencer',
//           style: TextStyle(color: AppColors.textSecondary),
//         ),
//         const SizedBox(height: 40),

//         _RoleCard(
//           label: 'Client',
//           subtitle: 'Réserve des terrains et des séances',
//           icon: Icons.sports_basketball,
//           role: 'CLIENT',
//           selected: selectedRole == 'CLIENT',
//           onTap: () => onRoleSelected('CLIENT'),
//         ),
//         const SizedBox(height: 16),
//         _RoleCard(
//           label: 'Coach',
//           subtitle: 'Propose des séances d\'entraînement',
//           icon: Icons.sports,
//           role: 'COACH',
//           selected: selectedRole == 'COACH',
//           onTap: () => onRoleSelected('COACH'),
//         ),
//         const SizedBox(height: 16),
//         _RoleCard(
//           label: 'Gestionnaire',
//           subtitle: 'Gère des terrains et des réservations',
//           icon: Icons.stadium,
//           role: 'GESTIONNAIRE',
//           selected: selectedRole == 'GESTIONNAIRE',
//           onTap: () => onRoleSelected('GESTIONNAIRE'),
//         ),

//         const Spacer(),

//         ElevatedButton(
//           onPressed: selectedRole != null ? onNext : null,
//           child: const Text('Continuer'),
//         ),
//       ],
//     );
//   }
// }

// class _RoleCard extends StatelessWidget {
//   final String label;
//   final String subtitle;
//   final IconData icon;
//   final String role;
//   final bool selected;
//   final VoidCallback onTap;

//   const _RoleCard({
//     required this.label,
//     required this.subtitle,
//     required this.icon,
//     required this.role,
//     required this.selected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: selected
//               ? AppColors.primary.withOpacity(0.15)
//               : AppColors.surface,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: selected ? AppColors.primary : Colors.transparent,
//             width: 1.5,
//           ),
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: selected
//                     ? AppColors.primary.withOpacity(0.2)
//                     : Colors.white10,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(
//                 icon,
//                 color: selected ? AppColors.primary : AppColors.textSecondary,
//                 size: 28,
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     label,
//                     style: TextStyle(
//                       color: selected ? AppColors.primary : Colors.white,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     subtitle,
//                     style: const TextStyle(
//                       color: AppColors.textSecondary,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (selected)
//               Icon(Icons.check_circle, color: AppColors.primary, size: 22),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';

class Step1RoleScreen extends StatelessWidget {
  final String? selectedRole;
  final Function(String) onRoleSelected;
  final VoidCallback onNext;

  const Step1RoleScreen({
    super.key,
    required this.selectedRole,
    required this.onRoleSelected,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Je suis un...',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Choisis ton profil pour commencer',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 40),

        _RoleCard(
          label: 'Client',
          subtitle: 'Réserve des terrains et des séances',
          icon: Icons.sports_basketball,
          role: 'CLIENT',
          selected: selectedRole == 'CLIENT',
          onTap: () => onRoleSelected('CLIENT'),
        ),
        const SizedBox(height: 16),
        _RoleCard(
          label: 'Coach',
          subtitle: 'Propose des séances d\'entraînement',
          icon: Icons.sports,
          role: 'COACH',
          selected: selectedRole == 'COACH',
          onTap: () => onRoleSelected('COACH'),
        ),
        const SizedBox(height: 16),
        _RoleCard(
          label: 'Gestionnaire',
          subtitle: 'Gère des terrains et des réservations',
          icon: Icons.stadium,
          role: 'GESTIONNAIRE',
          selected: selectedRole == 'GESTIONNAIRE',
          onTap: () => onRoleSelected('GESTIONNAIRE'),
        ),

        const SizedBox(height: 24),

        ElevatedButton(
          onPressed: selectedRole != null ? onNext : null,
          child: const Text('Continuer'),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final String role;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.role,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.15)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withOpacity(0.2)
                    : Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: selected ? AppColors.primary : Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, color: AppColors.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
