import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/models/terrain_model.dart';
import '../../../../core/services/cloudinary_upload_service.dart';
import '../../../../core/theme/app_theme.dart';
import 'gestionnaire_widgets.dart';
import '../../../../core/widgets/localisation_search_field.dart';

class TerrainFormSheet extends StatefulWidget {
  final List<String> types;
  final TerrainModel? initialTerrain;
  final Future<void> Function(
    String nom,
    String localisation,
    String type,
    double prixHeure,
    String description,
    String? imageUrl,
  )
  onSubmit;

  const TerrainFormSheet({
    super.key,
    required this.types,
    required this.onSubmit,
    this.initialTerrain,
  });

  @override
  State<TerrainFormSheet> createState() => _TerrainFormSheetState();
}

class _TerrainFormSheetState extends State<TerrainFormSheet> {
  static const _inputTextStyle = TextStyle(color: Colors.black87);

  final _nomController = TextEditingController();
  final _localisationController = TextEditingController();
  final _prixController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _cloudinaryUploadService = CloudinaryUploadService();

  String _selectedType = 'FOOT';
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final terrain = widget.initialTerrain;
    if (terrain == null) return;

    _nomController.text = terrain.nom;
    _localisationController.text = terrain.localisation;
    _prixController.text = terrain.prixHeure.toString();
    _descriptionController.text = terrain.description;
    _imageController.text = terrain.imageUrl ?? '';
    _selectedType = terrain.type;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _localisationController.dispose();
    _prixController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final nom = _nomController.text.trim();
    final localisation = _localisationController.text.trim();
    final prix = double.tryParse(_prixController.text.trim());
    final description = _descriptionController.text.trim();
    var imageUrl = _imageController.text.trim();

    if (nom.isEmpty || localisation.isEmpty || prix == null || prix <= 0) {
      setState(() => _errorMessage = 'Nom, localisation et prix sont requis');
      return;
    }

    if (_pickedImageBytes == null &&
        imageUrl.isNotEmpty &&
        !_isValidImageUrl(imageUrl)) {
      setState(() => _errorMessage = 'Le lien de la photo est invalide');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (_pickedImageBytes != null) {
        imageUrl = await _cloudinaryUploadService.uploadTerrainImage(
          bytes: _pickedImageBytes!,
          fileName: _pickedImageName ?? 'terrain.jpg',
        );
        _imageController.text = imageUrl;
      }

      await widget.onSubmit(
        nom,
        localisation,
        _selectedType,
        prix,
        description,
        imageUrl.isEmpty ? null : imageUrl,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isSaving = false;
      });
    }
  }

  bool _isValidImageUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'http' || uri.scheme == 'https');
  }

  Future<void> _pickLocalImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedImageBytes = bytes;
        _pickedImageName = image.name;
        _imageController.clear();
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Impossible de choisir la photo: $e';
      });
    }
  }

  void _clearLocalImage() {
    setState(() {
      _pickedImageBytes = null;
      _pickedImageName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    widget.initialTerrain == null
                        ? 'Ajouter un terrain'
                        : 'Modifier le terrain',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Annuler',
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  color: Colors.black54,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nomController,
              style: _inputTextStyle,
              cursorColor: AppColors.primary,
              decoration: _inputDecoration('Nom', Icons.stadium_outlined),
            ),
            const SizedBox(height: 12),
            LocalisationSearchField(
              controller: _localisationController,
              hintText: 'Localisation',
              isDark: false,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedType,
              decoration: _inputDecoration('Type', Icons.category),
              dropdownColor: Colors.white,
              style: _inputTextStyle,
              items: widget.types
                  .map(
                    (type) => DropdownMenuItem<String>(
                      value: type,
                      child: Text(type),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedType = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prixController,
              style: _inputTextStyle,
              cursorColor: AppColors.primary,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration('Prix par heure', Icons.payments),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              style: _inputTextStyle,
              cursorColor: AppColors.primary,
              maxLines: 3,
              decoration: _inputDecoration('Description', Icons.notes_outlined),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _imageController,
              style: _inputTextStyle,
              cursorColor: AppColors.primary,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
              decoration: _inputDecoration(
                'Lien de la photo (optionnel)',
                Icons.link,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickLocalImage,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Choisir une photo'),
                  ),
                ),
                if (_pickedImageBytes != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Retirer la photo',
                    onPressed: _clearLocalImage,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ],
            ),
            if (_pickedImageBytes != null) ...[
              const SizedBox(height: 8),
              Text(
                '${_pickedImageName ?? 'Photo selectionnee'} - apercu',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _pickedImageBytes!,
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'La photo sera envoyee vers Cloudinary a l enregistrement.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ] else if (_isValidImageUrl(_imageController.text.trim())) ...[
              const SizedBox(height: 12),
              TerrainImage(
                imageUrl: _imageController.text.trim(),
                width: double.infinity,
                height: 140,
                borderRadius: 12,
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.error),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add),
                label: Text(
                  widget.initialTerrain == null
                      ? 'Creer le terrain'
                      : 'Enregistrer les modifications',
                ),
              ),
            ),
          ],
        ),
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
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
