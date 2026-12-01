import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';

class Step2InfoScreen extends StatelessWidget {
  final TextEditingController nomController;
  final TextEditingController prenomController;
  final TextEditingController emailController;
  final TextEditingController telephoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step2InfoScreen({
    super.key,
    required this.nomController,
    required this.prenomController,
    required this.emailController,
    required this.telephoneController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isPasswordVisible,
    required this.isConfirmPasswordVisible,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onNext,
    required this.onBack,
  });

  // @override
  // Widget build(BuildContext context) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       const Text(
  //         'Tes informations',
  //         style: TextStyle(
  //           fontSize: 28,
  //           fontWeight: FontWeight.bold,
  //           color: Colors.white,
  //         ),
  //       ),
  //       const SizedBox(height: 8),
  //       const Text(
  //         'Remplis tes infos de base',
  //         style: TextStyle(color: AppColors.textSecondary),
  //       ),
  //       const SizedBox(height: 32),

  //       TextField(
  //         controller: nomController,
  //         decoration: const InputDecoration(
  //           hintText: 'Nom',
  //           prefixIcon: Icon(
  //             Icons.person_outline,
  //             color: AppColors.textSecondary,
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 12),

  //       TextField(
  //         controller: prenomController,
  //         decoration: const InputDecoration(
  //           hintText: 'Prénom',
  //           prefixIcon: Icon(
  //             Icons.person_outline,
  //             color: AppColors.textSecondary,
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 12),

  //       TextField(
  //         controller: emailController,
  //         keyboardType: TextInputType.emailAddress,
  //         decoration: const InputDecoration(
  //           hintText: 'Email',
  //           prefixIcon: Icon(
  //             Icons.email_outlined,
  //             color: AppColors.textSecondary,
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 12),

  //       TextField(
  //         controller: telephoneController,
  //         keyboardType: TextInputType.phone,
  //         decoration: const InputDecoration(
  //           hintText: 'Téléphone',
  //           prefixIcon: Icon(
  //             Icons.phone_outlined,
  //             color: AppColors.textSecondary,
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 12),

  //       TextField(
  //         controller: passwordController,
  //         obscureText: !isPasswordVisible,
  //         decoration: InputDecoration(
  //           hintText: 'Mot de passe',
  //           prefixIcon: const Icon(
  //             Icons.lock_outline,
  //             color: AppColors.textSecondary,
  //           ),
  //           suffixIcon: IconButton(
  //             icon: Icon(
  //               isPasswordVisible ? Icons.visibility : Icons.visibility_off,
  //               color: AppColors.textSecondary,
  //             ),
  //             onPressed: onTogglePassword,
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 12),

  //       TextField(
  //         controller: confirmPasswordController,
  //         obscureText: !isConfirmPasswordVisible,
  //         decoration: InputDecoration(
  //           hintText: 'Confirmer mot de passe',
  //           prefixIcon: const Icon(
  //             Icons.lock_outline,
  //             color: AppColors.textSecondary,
  //           ),
  //           suffixIcon: IconButton(
  //             icon: Icon(
  //               isConfirmPasswordVisible
  //                   ? Icons.visibility
  //                   : Icons.visibility_off,
  //               color: AppColors.textSecondary,
  //             ),
  //             onPressed: onToggleConfirmPassword,
  //           ),
  //         ),
  //       ),

  //       const Spacer(),

  //       Row(
  //         children: [
  //           Expanded(
  //             child: OutlinedButton(
  //               onPressed: onBack,
  //               style: OutlinedButton.styleFrom(
  //                 side: const BorderSide(color: AppColors.textSecondary),
  //                 foregroundColor: Colors.white,
  //               ),
  //               child: const Text('Retour'),
  //             ),
  //           ),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: ElevatedButton(
  //               onPressed: onNext,
  //               child: const Text('Continuer'),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tes informations',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Remplis tes infos de base',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 32),

                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    hintText: 'Nom',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: prenomController,
                  decoration: const InputDecoration(
                    hintText: 'Prénom',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Email',
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: telephoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: 'Téléphone',
                    prefixIcon: Icon(
                      Icons.phone_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    hintText: 'Mot de passe',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: onTogglePassword,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: confirmPasswordController,
                  obscureText: !isConfirmPasswordVisible,
                  decoration: InputDecoration(
                    hintText: 'Confirmer mot de passe',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isConfirmPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: onToggleConfirmPassword,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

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
}
