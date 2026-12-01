import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/models/coach_model.dart';
import '../../../../../core/services/cloudinary_upload_service.dart';
import '../../../../../constants/api_constants.dart';

class ProfilCoachTab extends ConsumerStatefulWidget {
  const ProfilCoachTab({super.key});

  @override
  ConsumerState<ProfilCoachTab> createState() => _ProfilCoachTabState();
}

class _ProfilCoachTabState extends ConsumerState<ProfilCoachTab> {
  CoachModel? _profil;
  bool _loading = true;
  bool _saving = false;
  bool _uploadingImage = false;
  String? _error;

  late TextEditingController _descriptionCtrl;
  late TextEditingController _experienceCtrl;
  late TextEditingController _tarifCtrl;
  late TextEditingController _adresseCtrl;

  final _picker = ImagePicker();
  final _cloudinary = CloudinaryUploadService();

  @override
  void initState() {
    super.initState();
    _descriptionCtrl = TextEditingController();
    _experienceCtrl = TextEditingController();
    _tarifCtrl = TextEditingController();
    _adresseCtrl = TextEditingController();
    _loadProfil();
  }

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    _experienceCtrl.dispose();
    _tarifCtrl.dispose();
    _adresseCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfil() async {
    final token = ref.read(authProvider)?.token ?? '';
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      final response = await dio.get(
        '/api/coachs/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final profil = CoachModel.fromJson(response.data);
      setState(() {
        _profil = profil;
        _descriptionCtrl.text = profil.description;
        _experienceCtrl.text = profil.experience;
        _tarifCtrl.text = profil.tarif.toInt().toString();
        _adresseCtrl.text = profil.adresseSalle;
        _loading = false;
      });
    } on DioException catch (e) {
      setState(() {
        _error =
            e.response?.data?['message']?.toString() ??
            'Impossible de charger le profil';
        _loading = false;
      });
    }
  }

  // ── Upload image ───────────────────────────────────────────
  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF252525),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Photo de profil',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _optionItem(
              icon: Icons.photo_library_outlined,
              label: 'Choisir depuis la galerie',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
            _optionItem(
              icon: Icons.camera_alt_outlined,
              label: 'Prendre une photo',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),

            if (_profil?.imageUrl != null && _profil!.imageUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _optionItem(
                icon: Icons.delete_outline,
                label: 'Supprimer la photo',
                color: AppColors.error,
                onTap: () {
                  Navigator.pop(context);
                  _supprimerPhoto();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _optionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: color, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (picked == null) return;

      setState(() => _uploadingImage = true);

      final bytes = await picked.readAsBytes();
      final url = await _cloudinary.uploadTerrainImage(
        bytes: bytes,
        fileName: picked.name,
      );

      await _saveImageUrl(url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  Future<void> _supprimerPhoto() async {
    await _saveImageUrl(null);
  }

  Future<void> _saveImageUrl(String? imageUrl) async {
    final token = ref.read(authProvider)?.token ?? '';
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      await dio.put(
        '/api/coachs/me',
        data: {
          'description': _descriptionCtrl.text.trim(),
          'experience': _experienceCtrl.text.trim(),
          'tarif': double.tryParse(_tarifCtrl.text.trim()) ?? 0,
          'adresseSalle': _adresseCtrl.text.trim(),
          'imageUrl': imageUrl,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      // Met à jour le state Riverpod pour rafraîchir le cercle en haut
      ref
          .read(authProvider.notifier)
          .updateProfile(
            prenom: ref.read(authProvider)?.prenom ?? '',
            nom: ref.read(authProvider)?.nom ?? '',
            email: ref.read(authProvider)?.email ?? '',
            imageUrl: imageUrl,
          );

      await _loadProfil();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              imageUrl == null ? 'Photo supprimée ✓' : 'Photo mise à jour ✓',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ??
          'Impossible de mettre à jour la photo';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
      }
    }
  }

  // ── Save profil ───────────────────────────────────────────
  Future<void> _saveProfil() async {
    final token = ref.read(authProvider)?.token ?? '';
    setState(() => _saving = true);
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      await dio.put(
        '/api/coachs/me',
        data: {
          'description': _descriptionCtrl.text.trim(),
          'experience': _experienceCtrl.text.trim(),
          'tarif': double.tryParse(_tarifCtrl.text.trim()) ?? 0,
          'adresseSalle': _adresseCtrl.text.trim(),
          'imageUrl': _profil?.imageUrl,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      ref
          .read(authProvider.notifier)
          .updateProfile(
            prenom: ref.read(authProvider)?.prenom ?? '',
            nom: ref.read(authProvider)?.nom ?? '',
            email: ref.read(authProvider)?.email ?? '',
            imageUrl: _profil?.imageUrl,
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil mis à jour ✓'),
          backgroundColor: AppColors.success,
        ),
      );
      _loadProfil();
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ??
          'Impossible de mettre à jour le profil';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 48),
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProfil,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          _buildHeader(),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Modifier mon profil',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _buildField(
                  label: 'Description',
                  controller: _descriptionCtrl,
                  hint: 'Décrivez votre expérience...',
                  maxLines: 3,
                  icon: Icons.info_outline,
                ),
                const SizedBox(height: 16),
                _buildField(
                  label: 'Expérience',
                  controller: _experienceCtrl,
                  hint: 'Ex: 5 ans de coaching football',
                  icon: Icons.workspace_premium_outlined,
                ),
                const SizedBox(height: 16),
                _buildField(
                  label: 'Tarif (FCFA/h)',
                  controller: _tarifCtrl,
                  hint: 'Ex: 20000',
                  keyboardType: TextInputType.number,
                  icon: Icons.payments_outlined,
                ),
                const SizedBox(height: 16),
                _buildField(
                  label: 'Adresse de la salle',
                  controller: _adresseCtrl,
                  hint: 'Ex: Dakar, Almadies',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _saveProfil,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Enregistrer les modifications'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final profil = _profil!;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        children: [
          // Avatar cliquable
          GestureDetector(
            onTap: _uploadingImage ? null : _showImageOptions,
            child: Stack(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.primary,
                  backgroundImage:
                      profil.imageUrl != null && profil.imageUrl!.isNotEmpty
                      ? NetworkImage(profil.imageUrl!)
                      : null,
                  child: _uploadingImage
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : profil.imageUrl == null || profil.imageUrl!.isEmpty
                      ? Text(
                          profil.prenom.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),

                // Icône crayon
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${profil.prenom} ${profil.nom}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 16),
              const SizedBox(width: 4),
              Text(
                profil.noteMoyenne.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _infoCard(
                icon: Icons.email_outlined,
                label: 'Email',
                value: profil.email,
              ),
              const SizedBox(width: 10),
              _infoCard(
                icon: Icons.phone_outlined,
                label: 'Téléphone',
                value: profil.telephone,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
