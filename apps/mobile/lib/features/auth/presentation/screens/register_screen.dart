import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/services/auth_service.dart';
import 'register/step1_role_screen.dart';
import 'register/step2_info_screen.dart';
import 'register/step3_role_info_screen.dart';
import 'register/step4_confirm_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final PageController _pageController = PageController();
  final _authService = AuthService();

  int _currentStep = 0;

  // Étape 1
  String? _selectedRole;

  // Étape 2 — infos communes
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // Étape 3 — infos spécifiques
  final _tarifController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _experienceController = TextEditingController();
  final _adresseSalleController = TextEditingController();
  final _adresseController = TextEditingController();
  final _villeController = TextEditingController();
  final _matriculeController = TextEditingController();

  // Étape 4
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _tarifController.dispose();
    _descriptionController.dispose();
    _experienceController.dispose();
    _adresseSalleController.dispose();
    _adresseController.dispose();
    _villeController.dispose();
    _matriculeController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  String? _validateStep2() {
    final nom = _nomController.text.trim();
    final prenom = _prenomController.text.trim();
    final email = _emailController.text.trim();
    final telephone = _telephoneController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (nom.isEmpty ||
        prenom.isEmpty ||
        email.isEmpty ||
        telephone.isEmpty ||
        password.isEmpty) {
      return 'Remplis tous les champs obligatoires';
    }
    if (password != confirm) return 'Les mots de passe ne correspondent pas';
    if (password.length < 8) return 'Mot de passe minimum 8 caractères';
    return null;
  }

  String? _validateStep3() {
    if (_selectedRole == 'COACH') {
      final tarif = double.tryParse(_tarifController.text.trim());
      if (tarif == null) return 'Entre un tarif valide (ex: 5000)';
    }
    return null;
  }

  void _onStep2Next() {
    final error = _validateStep2();
    if (error != null) {
      setState(() => _errorMessage = error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
      return;
    }
    setState(() => _errorMessage = null);
    _nextStep();
  }

  void _onStep3Next() {
    final error = _validateStep3();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
      return;
    }
    _nextStep();
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final role = UserRole.values.firstWhere(
        (r) => r.name == _selectedRole,
        orElse: () => UserRole.CLIENT,
      );

      final user = await _authService.register(
        RegisterRequest(
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          email: _emailController.text.trim(),
          motDePasse: _passwordController.text.trim(),
          telephone: _telephoneController.text.trim(),
          role: role,
          tarif: _selectedRole == 'COACH'
              ? double.tryParse(_tarifController.text.trim())
              : null,
          description: _selectedRole == 'COACH'
              ? _descriptionController.text.trim()
              : null,
          experience: _selectedRole == 'COACH'
              ? _experienceController.text.trim()
              : null,
          adresseSalle: _selectedRole == 'COACH'
              ? _adresseSalleController.text.trim()
              : null,
          adresse: _selectedRole == 'CLIENT'
              ? _adresseController.text.trim()
              : null,
          ville: _selectedRole == 'CLIENT'
              ? _villeController.text.trim()
              : null,
          matricule: _selectedRole == 'GESTIONNAIRE'
              ? _matriculeController.text.trim()
              : null,
        ),
      );

      ref.read(authProvider.notifier).login(user);

      if (!mounted) return;
      switch (user.role) {
        case UserRole.COACH:
          context.go(AppRoutes.homeCoach);
          break;
        case UserRole.GESTIONNAIRE:
          context.go(AppRoutes.homeGestionnaire);
          break;
        default:
          context.go(AppRoutes.homeClient);
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Indicateur de progression
              _buildProgressIndicator(),
              const SizedBox(height: 32),

              // Pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    Step1RoleScreen(
                      selectedRole: _selectedRole,
                      onRoleSelected: (role) =>
                          setState(() => _selectedRole = role),
                      onNext: _nextStep,
                    ),
                    Step2InfoScreen(
                      nomController: _nomController,
                      prenomController: _prenomController,
                      emailController: _emailController,
                      telephoneController: _telephoneController,
                      passwordController: _passwordController,
                      confirmPasswordController: _confirmPasswordController,
                      isPasswordVisible: _isPasswordVisible,
                      isConfirmPasswordVisible: _isConfirmPasswordVisible,
                      onTogglePassword: () => setState(
                        () => _isPasswordVisible = !_isPasswordVisible,
                      ),
                      onToggleConfirmPassword: () => setState(
                        () => _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible,
                      ),
                      onNext: _onStep2Next,
                      onBack: _prevStep,
                    ),
                    Step3RoleInfoScreen(
                      role: _selectedRole ?? 'CLIENT',
                      tarifController: _tarifController,
                      descriptionController: _descriptionController,
                      experienceController: _experienceController,
                      adresseSalleController: _adresseSalleController,
                      adresseController: _adresseController,
                      villeController: _villeController,
                      matriculeController: _matriculeController,
                      onNext: _onStep3Next,
                      onBack: _prevStep,
                    ),
                    Step4ConfirmScreen(
                      role: _selectedRole ?? 'CLIENT',
                      nom: _nomController.text,
                      prenom: _prenomController.text,
                      email: _emailController.text,
                      telephone: _telephoneController.text,
                      tarif: _tarifController.text,
                      experience: _experienceController.text,
                      ville: _villeController.text,
                      isLoading: _isLoading,
                      errorMessage: _errorMessage,
                      onSubmit: _handleSubmit,
                      onBack: _prevStep,
                    ),
                  ],
                ),
              ),

              // Lien login
              GestureDetector(
                onTap: () => context.go(AppRoutes.login),
                child: const Text.rich(
                  TextSpan(
                    text: 'Already have an account? ',
                    style: TextStyle(color: AppColors.textSecondary),
                    children: [
                      TextSpan(
                        text: 'Login',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: List.generate(4, (index) {
        final isActive = index <= _currentStep;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 4,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : Colors.white12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
