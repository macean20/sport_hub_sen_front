import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/models/disponibilite_coach_model.dart';
import '../../../../../constants/api_constants.dart';

class DisponibilitesCoachTab extends ConsumerStatefulWidget {
  const DisponibilitesCoachTab({super.key});

  @override
  ConsumerState<DisponibilitesCoachTab> createState() =>
      _DisponibilitesCoachTabState();
}

class _DisponibilitesCoachTabState
    extends ConsumerState<DisponibilitesCoachTab> {
  List<DisponibiliteCoachModel> _dispos = [];
  bool _loading = true;
  String? _error;

  static const _joursLabels = {
    'MONDAY': 'Lundi',
    'TUESDAY': 'Mardi',
    'WEDNESDAY': 'Mercredi',
    'THURSDAY': 'Jeudi',
    'FRIDAY': 'Vendredi',
    'SATURDAY': 'Samedi',
    'SUNDAY': 'Dimanche',
  };

  @override
  void initState() {
    super.initState();
    _loadDispos();
  }

  Future<void> _loadDispos() async {
    final token = ref.read(authProvider)?.token ?? '';
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      final response = await dio.get(
        '/api/disponibilites/coach/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data;
      final list = data is List ? data : (data['content'] as List? ?? []);
      setState(() {
        _dispos = list
            .map((json) => DisponibiliteCoachModel.fromJson(json))
            .toList();
        _loading = false;
      });
    } on DioException catch (e) {
      setState(() {
        _error =
            e.response?.data?['message']?.toString() ??
            'Impossible de charger les disponibilités';
        _loading = false;
      });
    }
  }

  void _showAddDispoSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddDispoSheet(
        onSaved: () {
          Navigator.pop(context);
          _loadDispos();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _error != null
            ? _buildError()
            : _dispos.isEmpty
            ? _buildEmpty()
            : RefreshIndicator(
                onRefresh: _loadDispos,
                color: AppColors.primary,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: _dispos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _buildDispoCard(_dispos[i]),
                ),
              ),

        // ── FAB ───────────────────────────────────────────────
        Positioned(
          bottom: 24,
          right: 20,
          child: FloatingActionButton.extended(
            onPressed: _showAddDispoSheet,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter'),
          ),
        ),
      ],
    );
  }

  Widget _buildDispoCard(DisponibiliteCoachModel dispo) {
    final jour = _joursLabels[dispo.jourSemaine] ?? dispo.jourSemaine;
    final isDisponible = dispo.statut == 'DISPONIBLE';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDisponible
              ? AppColors.success.withOpacity(0.35)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          // Badge jour
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isDisponible
                  ? AppColors.success.withOpacity(0.12)
                  : AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                jour.substring(0, 3).toUpperCase(),
                style: TextStyle(
                  color: isDisponible ? AppColors.success : AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Infos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jour,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_hm(dispo.heureDebut)} → ${_hm(dispo.heureFin)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.date_range,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      // ← ajoute Flexible ici
                      child: Text(
                        '${_formatDate(dispo.dateDebut)} → ${_formatDate(dispo.dateFin)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis, // ← et ça
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Statut
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDisponible
                  ? AppColors.success.withOpacity(0.15)
                  : AppColors.error.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isDisponible ? 'Disponible' : dispo.statut,
              style: TextStyle(
                color: isDisponible ? AppColors.success : AppColors.error,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.event_available,
            color: AppColors.textSecondary,
            size: 52,
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucune disponibilité définie',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ajoutez vos créneaux pour\nrecevoir des réservations',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadDispos,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  String _hm(String time) => time.length >= 5 ? time.substring(0, 5) : time;

  String _formatDate(String date) {
    try {
      final d = DateTime.parse(date);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return date;
    }
  }
}

// ── Bottom sheet ajout disponibilité ─────────────────────────────────────────

class _AddDispoSheet extends ConsumerStatefulWidget {
  final VoidCallback onSaved;
  const _AddDispoSheet({required this.onSaved});

  @override
  ConsumerState<_AddDispoSheet> createState() => _AddDispoSheetState();
}

class _AddDispoSheetState extends ConsumerState<_AddDispoSheet> {
  String _jourSemaine = 'MONDAY';
  TimeOfDay _heureDebut = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _heureFin = const TimeOfDay(hour: 17, minute: 0);
  DateTime _dateDebut = DateTime.now();
  DateTime _dateFin = DateTime.now().add(const Duration(days: 30));
  bool _loading = false;
  String? _error;

  static const _jours = [
    {'key': 'MONDAY', 'label': 'Lundi'},
    {'key': 'TUESDAY', 'label': 'Mardi'},
    {'key': 'WEDNESDAY', 'label': 'Mercredi'},
    {'key': 'THURSDAY', 'label': 'Jeudi'},
    {'key': 'FRIDAY', 'label': 'Vendredi'},
    {'key': 'SATURDAY', 'label': 'Samedi'},
    {'key': 'SUNDAY', 'label': 'Dimanche'},
  ];

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickTime(bool isDebut) async {
    final t = await showTimePicker(
      context: context,
      initialTime: isDebut ? _heureDebut : _heureFin,
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (t != null) setState(() => isDebut ? _heureDebut = t : _heureFin = t);
  }

  Future<void> _pickDate(bool isDebut) async {
    final d = await showDatePicker(
      context: context,
      initialDate: isDebut ? _dateDebut : _dateFin,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => isDebut ? _dateDebut = d : _dateFin = d);
  }

  Future<void> _save() async {
    final token = ref.read(authProvider)?.token ?? '';
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      await dio.post(
        '/api/disponibilites/coach/me',
        data: {
          'jourSemaine': _jourSemaine,
          'heureDebut': _formatTime(_heureDebut),
          'heureFin': _formatTime(_heureFin),
          'dateDebut': _formatDate(_dateDebut),
          'dateFin': _formatDate(_dateFin),
          'statut': 'DISPONIBLE',
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      widget.onSaved();
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ??
          'Impossible de créer la disponibilité';
      setState(() {
        _error = msg;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF252525),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Ajouter une disponibilité',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Jour
          const Text(
            'Jour de la semaine',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _jourSemaine,
                isExpanded: true,
                dropdownColor: AppColors.surface,
                style: const TextStyle(color: Colors.white),
                items: _jours
                    .map(
                      (j) => DropdownMenuItem(
                        value: j['key'],
                        child: Text(j['label']!),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _jourSemaine = v!),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Horaires
          Row(
            children: [
              Expanded(
                child: _timePicker(
                  'Heure début',
                  _heureDebut,
                  () => _pickTime(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _timePicker(
                  'Heure fin',
                  _heureFin,
                  () => _pickTime(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Dates
          Row(
            children: [
              Expanded(
                child: _datePicker(
                  'Date début',
                  _dateDebut,
                  () => _pickDate(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _datePicker(
                  'Date fin',
                  _dateFin,
                  () => _pickDate(false),
                ),
              ),
            ],
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ],
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Enregistrer'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timePicker(String label, TimeOfDay time, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _datePicker(String label, DateTime date, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.primary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
