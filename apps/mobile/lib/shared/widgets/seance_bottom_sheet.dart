import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/coach_model.dart';
import '../../core/models/disponibilite_coach_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/coach_service.dart';

class SeanceBottomSheet extends ConsumerStatefulWidget {
  final CoachModel coach;

  const SeanceBottomSheet({super.key, required this.coach});

  @override
  ConsumerState<SeanceBottomSheet> createState() => _SeanceBottomSheetState();
}

class _SeanceBottomSheetState extends ConsumerState<SeanceBottomSheet> {
  final _coachService = CoachService();

  int _step = 1;

  List<DisponibiliteCoachModel> _disponibilites = [];
  bool _isLoadingDispos = true;

  DateTime? _selectedDate;
  DisponibiliteCoachModel? _dispoSelectionnee;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _chargerDisponibilites();
  }

  // ─── Formatters ──────────────────────────────────────────────────────────

  String _formatDate(DateTime date) {
    final y = date.year;
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatDateAffichage(DateTime date) {
    const jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    const mois = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
      'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return '${jours[date.weekday - 1]} ${date.day} ${mois[date.month - 1]} ${date.year}';
  }

  // ─── Logique ─────────────────────────────────────────────────────────────

  Future<void> _chargerDisponibilites() async {
    final token = ref.read(authProvider)?.token ?? '';
    try {
      final dispos = await _coachService.getDisponibilitesCoach(
        widget.coach.id,
        token,
      );
      setState(() {
        _disponibilites =
            dispos.where((d) => d.statut == 'DISPONIBLE').toList();
        _isLoadingDispos = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoadingDispos = false;
      });
    }
  }

  // Génère les 30 prochains jours disponibles selon les dispos du coach
  List<DateTime> get _joursDisponibles {
    final jours = <DateTime>[];
    final aujourdhui = DateTime.now();

    for (int i = 1; i <= 60; i++) {
      final date = aujourdhui.add(Duration(days: i));
      final dispo = _disponibilitesPourDate(date);
      if (dispo != null) jours.add(date);
      if (jours.length >= 30) break;
    }
    return jours;
  }

  // Retourne la dispo qui couvre cette date (jour semaine + plage de dates)
  DisponibiliteCoachModel? _disponibilitesPourDate(DateTime date) {
    for (final d in _disponibilites) {
      if (d.weekday != date.weekday) continue;
      if (d.dateDebut.isEmpty || d.dateFin.isEmpty) continue;
      final debut = DateTime.parse(d.dateDebut);
      final fin = DateTime.parse(d.dateFin);
      if (!date.isBefore(debut) && !date.isAfter(fin)) return d;
    }
    return null;
  }

  double get _duree {
    if (_dispoSelectionnee == null) return 0;
    final debut = int.parse(_dispoSelectionnee!.heureDebut.substring(0, 2));
    final fin = int.parse(_dispoSelectionnee!.heureFin.substring(0, 2));
    return (fin - debut).toDouble();
  }

  double get _prixTotal => _duree * widget.coach.tarif;

  Future<void> _confirmerSeance() async {
    if (_selectedDate == null || _dispoSelectionnee == null) return;

    final token = ref.read(authProvider)?.token ?? '';
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final seance = SeanceModel(
        coachId: widget.coach.id,
        dateSeance: _formatDate(_selectedDate!),
        heureDebut: _dispoSelectionnee!.heureDebut,
        heureFin: _dispoSelectionnee!.heureFin,
      );

      await _coachService.reserverSeance(seance, token);

      if (!mounted) return;
      Navigator.pop(context);
      _showSuccessDialog();
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ─── UI ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            '${widget.coach.prenom} ${widget.coach.nom}',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
          Text(
            widget.coach.description,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 8),

          _buildStepIndicator(),
          const SizedBox(height: 20),

          if (_isLoadingDispos)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (_disponibilites.isEmpty)
            _buildAucuneDisponibilite()
          else ...[
            if (_step == 1) _buildStepDate(),
            if (_step == 2) _buildStepConfirmation(),
          ],

          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: AppColors.error, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                          color: AppColors.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildAucuneDisponibilite() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.event_busy, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text(
              'Aucune disponibilité',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black54),
            ),
            const SizedBox(height: 4),
            const Text(
              'Ce coach n\'a pas encore configuré ses disponibilités.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    const labels = ['Date', 'Confirmation'];
    return Row(
      children: List.generate(2, (i) {
        final active = _step == i + 1;
        final done = _step > i + 1;
        return Expanded(
          child: Row(
            children: [
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 1,
                    color: done || active
                        ? AppColors.primary
                        : Colors.grey.shade300,
                  ),
                ),
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done || active
                          ? AppColors.primary
                          : Colors.grey.shade200,
                    ),
                    child: Center(
                      child: done
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 14)
                          : Text(
                              '${i + 1}',
                              style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : Colors.grey.shade500,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 10,
                      color: active || done
                          ? AppColors.primary
                          : Colors.grey.shade400,
                      fontWeight:
                          active ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              if (i < 1)
                Expanded(
                  child: Container(
                    height: 1,
                    color: _step > i + 1
                        ? AppColors.primary
                        : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ─── Étape 1 : Jours disponibles ─────────────────────────────────────────

  Widget _buildStepDate() {
    final jours = _joursDisponibles;

    // Groupe les jours par nom de jour pour afficher l'info
    final joursNoms = _disponibilites
        .map((d) => d.jourSemaine)
        .toSet()
        .map((j) => _jourFr(j))
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Badge info jours disponibles
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline,
                  color: AppColors.primary, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Disponible le $joursNoms · ${_disponibilites.first.heureDebut.substring(0, 5)} – ${_disponibilites.first.heureFin.substring(0, 5)}',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'CHOISIR UN JOUR',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),

        if (jours.isEmpty)
          const Text(
            'Aucun jour disponible dans les 60 prochains jours.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          )
        else
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: jours.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final date = jours[i];
                final selected = _selectedDate != null &&
                    _formatDate(date) == _formatDate(_selectedDate!);
                const joursLabels = [
                  'LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'
                ];
                const moisLabels = [
                  'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
                  'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
                ];
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedDate = date;
                    _dispoSelectionnee =
                        _disponibilitesPourDate(date);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 58,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: selected
                          ? null
                          : Border.all(
                              color: Colors.grey.shade200),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          joursLabels[date.weekday - 1],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Colors.white70
                                : Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                        Text(
                          moisLabels[date.month - 1],
                          style: TextStyle(
                            fontSize: 10,
                            color: selected
                                ? Colors.white70
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _selectedDate == null
                ? null
                : () => setState(() {
                      _step = 2;
                      _errorMessage = null;
                    }),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade200,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              _selectedDate == null
                  ? 'Sélectionner un jour'
                  : 'Continuer avec le ${_formatDateAffichage(_selectedDate!)}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _selectedDate == null
                    ? Colors.grey.shade400
                    : Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Étape 2 : Confirmation ───────────────────────────────────────────────

  Widget _buildStepConfirmation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => setState(() {
                _step = 1;
                _errorMessage = null;
              }),
              child: const Icon(Icons.arrow_back_ios,
                  size: 16, color: AppColors.primary),
            ),
            const SizedBox(width: 6),
            const Text(
              'Récapitulatif',
              style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _recapRow(Icons.person_outline, 'Coach',
                  '${widget.coach.prenom} ${widget.coach.nom}'),
              _divider(),
              _recapRow(Icons.calendar_today, 'Date',
                  _formatDateAffichage(_selectedDate!)),
              _divider(),
              _recapRow(
                Icons.access_time,
                'Créneau',
                '${_dispoSelectionnee!.heureDebut.substring(0, 5)} – ${_dispoSelectionnee!.heureFin.substring(0, 5)}',
              ),
              _divider(),
              _recapRow(Icons.timer_outlined, 'Durée',
                  '${_duree.toInt()} heure${_duree > 1 ? 's' : ''}'),
              _divider(),
              _recapRow(Icons.payments_outlined, 'Total',
                  '${_prixTotal.toInt()} FCFA',
                  highlight: true),
            ],
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _confirmerSeance,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Text(
                    'Confirmer la séance',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _divider() => Divider(height: 16, color: Colors.grey.shade200);

  Widget _recapRow(IconData icon, String label, String value,
      {bool highlight = false}) {
    return Row(
      children: [
        Icon(icon,
            size: 16,
            color:
                highlight ? AppColors.primary : Colors.grey.shade500),
        const SizedBox(width: 10),
        Text(label,
            style:
                TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: highlight ? AppColors.primary : Colors.black87,
          ),
        ),
      ],
    );
  }

  String _jourFr(String jour) {
    const map = {
      'MONDAY': 'Lundi', 'TUESDAY': 'Mardi', 'WEDNESDAY': 'Mercredi',
      'THURSDAY': 'Jeudi', 'FRIDAY': 'Vendredi',
      'SATURDAY': 'Samedi', 'SUNDAY': 'Dimanche',
    };
    return map[jour] ?? jour;
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle,
                    color: AppColors.primary, size: 40),
              ),
              const SizedBox(height: 16),
              const Text('Séance confirmée !',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
              const SizedBox(height: 8),
              const Text(
                'Votre séance a été réservée avec succès.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _recapRow(Icons.person_outline, 'Coach',
                        '${widget.coach.prenom} ${widget.coach.nom}'),
                    _divider(),
                    _recapRow(Icons.calendar_today, 'Date',
                        _formatDateAffichage(_selectedDate!)),
                    _divider(),
                    _recapRow(
                      Icons.access_time,
                      'Créneau',
                      '${_dispoSelectionnee!.heureDebut.substring(0, 5)} – ${_dispoSelectionnee!.heureFin.substring(0, 5)}',
                    ),
                    _divider(),
                    _recapRow(Icons.payments_outlined, 'Total',
                        '${_prixTotal.toInt()} FCFA',
                        highlight: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('OK',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}