import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/terrain_model.dart';
import '../../core/models/reservation_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/reservation_service.dart';
import '../../core/services/paiement_service.dart';

// Représente un créneau d'1h avec son statut
class _Creneau {
  final String heureDebut; // "10:00:00"
  final String heureFin; // "11:00:00"
  final bool disponible;

  const _Creneau({
    required this.heureDebut,
    required this.heureFin,
    required this.disponible,
  });

  String get label =>
      '${heureDebut.substring(0, 5)} – ${heureFin.substring(0, 5)}';
}

class ReservationBottomSheet extends ConsumerStatefulWidget {
  final TerrainModel terrain;

  const ReservationBottomSheet({super.key, required this.terrain});

  @override
  ConsumerState<ReservationBottomSheet> createState() =>
      _ReservationBottomSheetState();
}

class _ReservationBottomSheetState
    extends ConsumerState<ReservationBottomSheet> {
  final _reservationService = ReservationService();
  final _paiementService = PaiementService();

  // Étape 1 : choix de date
  // Étape 2 : choix du créneau
  // Étape 3 : confirmation + choix paiement
  int _step = 1;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  List<_Creneau> _creneaux = [];
  _Creneau? _selectedCreneau;

  bool _isLoadingCreneaux = false;
  bool _isConfirming = false;
  bool _isPayingNow = false;
  String? _errorMessage;

  // Choix de paiement à l'étape 3
  // 'MAINTENANT' ou 'APRES'
  String? _modePaiement;
  // 'WAVE', 'ORANGE_MONEY', 'ESPECES'
  String? _methodePaiement;

  // Variables créneau flexible
  int _nombreHeures = 1;
  String? _heureDebutSelectionnee;

  // ─── Formatters ───────────────────────────────────────────────────────────

  String _formatDate(DateTime date) {
    final y = date.year;
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatDateAffichage(DateTime date) {
    const jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    const mois = [
      'Jan',
      'Fév',
      'Mar',
      'Avr',
      'Mai',
      'Jun',
      'Jul',
      'Aoû',
      'Sep',
      'Oct',
      'Nov',
      'Déc',
    ];
    return '${jours[date.weekday - 1]} ${date.day} ${mois[date.month - 1]} ${date.year}';
  }

  String _intToHeure(int h) => '${h.toString().padLeft(2, '0')}:00:00';

  // ─── Logique créneaux ─────────────────────────────────────────────────────

  List<String> _genererHeures(String heureDebut, String heureFin) {
    final debut = int.parse(heureDebut.substring(0, 2));
    final fin = int.parse(heureFin.substring(0, 2));
    return [for (var h = debut; h < fin; h++) _intToHeure(h)];
  }

  Future<void> _chargerCreneaux() async {
    setState(() {
      _isLoadingCreneaux = true;
      _errorMessage = null;
      _creneaux = [];
      _selectedCreneau = null;
    });

    final token = ref.read(authProvider)?.token ?? '';
    final dateStr = _formatDate(_selectedDate);

    try {
      final dispos = await _reservationService.getDisponibilites(
        widget.terrain.id,
        token,
      );

      final jourDeLaSemaine = _selectedDate.weekday;
      final disposDuJour = dispos.where((d) {
        if (d.weekday != jourDeLaSemaine) return false;
        if (d.statut != 'DISPONIBLE') return false;
        final debut = DateTime.parse(d.dateDebut);
        final fin = DateTime.parse(d.dateFin);
        return !_selectedDate.isBefore(debut) && !_selectedDate.isAfter(fin);
      }).toList();

      if (disposDuJour.isEmpty) {
        setState(() {
          _errorMessage = 'Aucune disponibilité configurée pour ce jour.';
          _isLoadingCreneaux = false;
        });
        return;
      }

      final toutesLesHeures = <String>{};
      for (final d in disposDuJour) {
        toutesLesHeures.addAll(_genererHeures(d.heureDebut, d.heureFin));
      }
      final heuresSorted = toutesLesHeures.toList()..sort();

      final futures = heuresSorted.map((h) {
        final hDebut = h;
        final hFin = _intToHeure(int.parse(h.substring(0, 2)) + 1);
        return _reservationService
            .checkCreneau(
              terrainId: widget.terrain.id,
              date: dateStr,
              heureDebut: hDebut,
              heureFin: hFin,
              token: token,
            )
            .then(
              (dispo) => _Creneau(
                heureDebut: hDebut,
                heureFin: hFin,
                disponible: dispo,
              ),
            );
      });

      final resultats = await Future.wait(futures);

      setState(() {
        _creneaux = resultats;
        _isLoadingCreneaux = false;
        _step = 2;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoadingCreneaux = false;
      });
    }
  }

  // ─── Calcul heure de fin ──────────────────────────────────────────────────

  String _calculerHeureFin() {
    if (_heureDebutSelectionnee == null) return '';
    final heureDebut = int.parse(_heureDebutSelectionnee!.substring(0, 2));
    final heureFin = heureDebut + _nombreHeures;
    return '${heureFin.toString().padLeft(2, '0')}:00';
  }

  void _validerCreneau() {
    if (_heureDebutSelectionnee == null) return;

    final heureFin = _intToHeure(
      int.parse(_heureDebutSelectionnee!.substring(0, 2)) + _nombreHeures,
    );

    final heureDebutInt = int.parse(_heureDebutSelectionnee!.substring(0, 2));
    final heureFinInt = heureDebutInt + _nombreHeures;

    bool toutDisponible = true;
    for (int h = heureDebutInt; h < heureFinInt; h++) {
      final hDebut = _intToHeure(h);
      final creneau = _creneaux.firstWhere(
        (c) => c.heureDebut == hDebut,
        orElse: () => _Creneau(
          heureDebut: hDebut,
          heureFin: _intToHeure(h + 1),
          disponible: false,
        ),
      );
      if (!creneau.disponible) {
        toutDisponible = false;
        break;
      }
    }

    if (!toutDisponible) {
      setState(
        () => _errorMessage =
            'Un créneau dans cette plage est déjà réservé. Réduisez la durée.',
      );
      return;
    }

    setState(() {
      _selectedCreneau = _Creneau(
        heureDebut: _heureDebutSelectionnee!,
        heureFin: heureFin,
        disponible: true,
      );
      _step = 3;
      _errorMessage = null;
      // Reset choix paiement quand on revient à l'étape 3
      _modePaiement = null;
      _methodePaiement = null;
    });
  }

  // ─── Confirmation réservation ─────────────────────────────────────────────

  Future<void> _confirmerReservation() async {
    if (_selectedCreneau == null) return;
    if (_modePaiement == null) return;
    if (_modePaiement == 'MAINTENANT' && _methodePaiement == null) return;

    final token = ref.read(authProvider)?.token ?? '';

    setState(() {
      _isConfirming = true;
      _errorMessage = null;
    });

    try {
      final reservation = ReservationModel(
        terrainId: widget.terrain.id,
        dateReservation: _formatDate(_selectedDate),
        heureDebut: _selectedCreneau!.heureDebut,
        heureFin: _selectedCreneau!.heureFin,
      );

      final result = await _reservationService.reserver(reservation, token);

      int? resId;
      if (result is Map && result['id'] != null) {
        resId = (result['id'] as num).toInt();
      }

      // Cas Wave / Orange Money → lancer paiement immédiatement
      if (_modePaiement == 'MAINTENANT' &&
          (_methodePaiement == 'WAVE' || _methodePaiement == 'ORANGE_MONEY') &&
          resId != null) {
        Navigator.pop(context);
        await _lancerPaiementMobileMoney(resId, _methodePaiement!);
        return;
      }

      // Cas Espèces ou Payer après → dialog de succès adapté
      if (mounted) Navigator.pop(context);
      _showSuccessDialog(resId);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isConfirming = false);
    }
  }

  Future<void> _lancerPaiementMobileMoney(
    int reservationId,
    String methode,
  ) async {
    final token = ref.read(authProvider)?.token ?? '';

    setState(() => _isPayingNow = true);

    try {
      // POST /api/paiements → { reservationId, methode }
      final paymentUrl = await _paiementService.payer(
        reservationId: reservationId,
        token: token,
        methode: methode,
      );

      final uri = Uri.parse(paymentUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Impossible d\'ouvrir la page de paiement'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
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
      if (mounted) setState(() => _isPayingNow = false);
    }
  }

  // ─── UI principale ────────────────────────────────────────────────────────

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
          // Handle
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
            widget.terrain.nom,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            widget.terrain.localisation,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 8),

          _buildStepIndicator(),
          const SizedBox(height: 20),

          if (_step == 1) _buildStepDate(),
          if (_step == 2) _buildStepCreneaux(),
          if (_step == 3) _buildStepConfirmation(),

          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ],

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ─── Indicateur d'étapes ──────────────────────────────────────────────────

  Widget _buildStepIndicator() {
    const labels = ['Date', 'Créneau', 'Confirmation'];
    return Row(
      children: List.generate(3, (i) {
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
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 14,
                            )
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
                      fontWeight: active ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              if (i < 2)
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

  // ─── Étape 1 : Date ───────────────────────────────────────────────────────

  Widget _buildStepDate() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CHOISIR LA DATE',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 14,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final date = DateTime.now().add(Duration(days: i + 1));
              final selected = _formatDate(date) == _formatDate(_selectedDate);
              const jours = ['LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'];
              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 52,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        jours[date.weekday - 1],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: selected
                              ? Colors.white70
                              : Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: selected ? Colors.white : Colors.black87,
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
            onPressed: _isLoadingCreneaux ? null : _chargerCreneaux,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _isLoadingCreneaux
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Voir les créneaux du ${_formatDateAffichage(_selectedDate)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ],
    );
  }

  // ─── Étape 2 : Créneaux ───────────────────────────────────────────────────

  Widget _buildStepCreneaux() {
    final heuresDebut = _creneaux
        .where((c) => c.disponible)
        .map((c) => c.heureDebut)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => setState(() {
                _step = 1;
                _errorMessage = null;
                _heureDebutSelectionnee = null;
              }),
              child: const Icon(
                Icons.arrow_back_ios,
                size: 16,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _formatDateAffichage(_selectedDate),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${heuresDebut.length} heure${heuresDebut.length > 1 ? 's' : ''} disponible${heuresDebut.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _legendeDot(AppColors.primary, 'Disponible'),
            const SizedBox(width: 16),
            _legendeDot(Colors.grey.shade300, 'Déjà réservé'),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'HEURE DE DÉBUT',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _creneaux.map((c) {
            final selected = _heureDebutSelectionnee == c.heureDebut;
            return GestureDetector(
              onTap: c.disponible
                  ? () => setState(() {
                      _heureDebutSelectionnee = c.heureDebut;
                      _nombreHeures = 1;
                      _selectedCreneau = null;
                    })
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: !c.disponible
                      ? Colors.grey.shade100
                      : selected
                      ? AppColors.primary
                      : AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: !c.disponible
                        ? Colors.grey.shade200
                        : selected
                        ? AppColors.primary
                        : AppColors.primary.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  c.heureDebut.substring(0, 5),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: !c.disponible
                        ? Colors.grey.shade400
                        : selected
                        ? Colors.white
                        : AppColors.primary,
                    decoration: !c.disponible
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        if (_heureDebutSelectionnee != null) ...[
          const SizedBox(height: 20),
          const Text(
            'NOMBRE D\'HEURES',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              GestureDetector(
                onTap: _nombreHeures > 1
                    ? () => setState(() => _nombreHeures--)
                    : null,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _nombreHeures > 1
                        ? AppColors.primary.withOpacity(0.1)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _nombreHeures > 1
                          ? AppColors.primary.withOpacity(0.3)
                          : Colors.grey.shade200,
                    ),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: _nombreHeures > 1
                        ? AppColors.primary
                        : Colors.grey.shade300,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '$_nombreHeures heure${_nombreHeures > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () => setState(() => _nombreHeures++),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    'Fin : ${_calculerHeureFin()}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _heureDebutSelectionnee == null ? null : _validerCreneau,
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
              _heureDebutSelectionnee == null
                  ? 'Sélectionner une heure de début'
                  : 'Continuer — $_nombreHeures heure${_nombreHeures > 1 ? 's' : ''}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _heureDebutSelectionnee == null
                    ? Colors.grey.shade400
                    : Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Étape 3 : Confirmation + choix paiement ──────────────────────────────

  Widget _buildStepConfirmation() {
    final duree =
        int.parse(_selectedCreneau!.heureFin.substring(0, 2)) -
        int.parse(_selectedCreneau!.heureDebut.substring(0, 2));
    final prix = duree * widget.terrain.prixHeure;

    // Bouton actif si : mode "APRES", ou mode "MAINTENANT" + méthode choisie
    final bool peutConfirmer =
        _modePaiement == 'APRES' ||
        (_modePaiement == 'MAINTENANT' && _methodePaiement != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête retour
        Row(
          children: [
            GestureDetector(
              onTap: () => setState(() {
                _step = 2;
                _errorMessage = null;
              }),
              child: const Icon(
                Icons.arrow_back_ios,
                size: 16,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Confirmation',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Récapitulatif ──────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _recapRow(Icons.stadium_outlined, 'Terrain', widget.terrain.nom),
              _divider(),
              _recapRow(
                Icons.calendar_today,
                'Date',
                _formatDateAffichage(_selectedDate),
              ),
              _divider(),
              _recapRow(Icons.access_time, 'Créneau', _selectedCreneau!.label),
              _divider(),
              _recapRow(
                Icons.timer_outlined,
                'Durée',
                '$duree heure${duree > 1 ? 's' : ''}',
              ),
              _divider(),
              _recapRow(
                Icons.payments_outlined,
                'Total',
                '${prix.toInt()} FCFA',
                highlight: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Mode de paiement ───────────────────────────────────
        const Text(
          'MODE DE PAIEMENT',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),

        _modePaiementTile(
          label: 'Payer maintenant',
          sublabel: 'Wave, Orange Money ou Espèces sur place',
          icon: Icons.payment_outlined,
          value: 'MAINTENANT',
        ),
        const SizedBox(height: 8),
        _modePaiementTile(
          label: 'Payer après utilisation',
          sublabel: 'Le gestionnaire encaissera après la séance',
          icon: Icons.schedule_outlined,
          value: 'APRES',
        ),

        // ── Méthode (visible si "Payer maintenant") ────────────
        if (_modePaiement == 'MAINTENANT') ...[
          const SizedBox(height: 16),
          const Text(
            'MÉTHODE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _methodeTile('WAVE', '🌊', 'Wave', const Color(0xFF1B9AE4)),
              const SizedBox(width: 8),
              _methodeTile(
                'ORANGE_MONEY',
                '🟠',
                'Orange Money',
                const Color(0xFFFF6600),
              ),
              const SizedBox(width: 8),
              _methodeTile('ESPECES', '💵', 'Espèces', const Color(0xFF2ECC71)),
            ],
          ),
        ],

        const SizedBox(height: 20),

        // ── Bouton confirmer ───────────────────────────────────
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (!peutConfirmer || _isConfirming)
                ? null
                : _confirmerReservation,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade200,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _isConfirming
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    peutConfirmer
                        ? 'Confirmer la réservation'
                        : 'Choisir un mode de paiement',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: peutConfirmer
                          ? Colors.white
                          : Colors.grey.shade400,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // ─── Tuile mode paiement (radio visuel) ───────────────────────────────────

  Widget _modePaiementTile({
    required String label,
    required String sublabel,
    required IconData icon,
    required String value,
  }) {
    final selected = _modePaiement == value;
    return GestureDetector(
      onTap: () => setState(() {
        _modePaiement = value;
        if (value == 'APRES') _methodePaiement = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.06)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade200,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primary : Colors.grey.shade400,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: selected ? AppColors.primary : Colors.black87,
                    ),
                  ),
                  Text(
                    sublabel,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            // Bouton radio visuel
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.grey.shade300,
                  width: 2,
                ),
                color: selected ? AppColors.primary : Colors.transparent,
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // ─── Tuile méthode compacte ───────────────────────────────────────────────

  Widget _methodeTile(String value, String emoji, String label, Color color) {
    final selected = _methodePaiement == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _methodePaiement = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.10) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : Colors.grey.shade200,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? color : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Dialog de succès ─────────────────────────────────────────────────────

  void _showSuccessDialog(int? reservationId) {
    final duree =
        int.parse(_selectedCreneau!.heureFin.substring(0, 2)) -
        int.parse(_selectedCreneau!.heureDebut.substring(0, 2));
    final prix = duree * widget.terrain.prixHeure;

    final bool payerApres = _modePaiement == 'APRES';
    final bool especesSurPlace =
        _modePaiement == 'MAINTENANT' && _methodePaiement == 'ESPECES';

    final String sousTitre = payerApres
        ? 'Votre paiement sera effectué après la séance.'
        : especesSurPlace
        ? 'Présentez-vous avec ${prix.toInt()} FCFA en espèces.'
        : 'Votre terrain a été réservé avec succès.';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône succès
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Réservation confirmée !',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                sousTitre,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              // Badge paiement en attente
              if (payerApres || especesSurPlace) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule,
                        color: Colors.orange,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        especesSurPlace
                            ? 'À régler en espèces sur place'
                            : 'Paiement en attente',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Récap
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _recapRow(
                      Icons.stadium_outlined,
                      'Terrain',
                      widget.terrain.nom,
                    ),
                    _divider(),
                    _recapRow(
                      Icons.calendar_today,
                      'Date',
                      _formatDateAffichage(_selectedDate),
                    ),
                    _divider(),
                    _recapRow(
                      Icons.access_time,
                      'Créneau',
                      _selectedCreneau!.label,
                    ),
                    _divider(),
                    _recapRow(
                      Icons.payments_outlined,
                      'Total',
                      '${prix.toInt()} FCFA',
                      highlight: true,
                    ),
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
                  child: const Text(
                    'Voir mes réservations',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Helpers UI ───────────────────────────────────────────────────────────

  Widget _divider() => Divider(height: 16, color: Colors.grey.shade200);

  Widget _recapRow(
    IconData icon,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: highlight ? AppColors.primary : Colors.grey.shade500,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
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

  Widget _legendeDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
