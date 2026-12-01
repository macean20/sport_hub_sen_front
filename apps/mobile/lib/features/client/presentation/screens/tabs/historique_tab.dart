import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/services/reservation_service.dart';
import '../../../../../core/services/coach_service.dart';
import '../../../../../core/services/paiement_service.dart';
import '../../../../../core/services/evaluation_service.dart';
import '../../../../../core/models/reservation_model.dart';
import '../../../../../core/models/coach_model.dart';

class HistoriqueTab extends ConsumerStatefulWidget {
  const HistoriqueTab({super.key});

  @override
  ConsumerState<HistoriqueTab> createState() => _HistoriqueTabState();
}

class _HistoriqueTabState extends ConsumerState<HistoriqueTab> {
  final _reservationService = ReservationService();
  final _coachService = CoachService();
  final _paiementService = PaiementService();
  final _evaluationService = EvaluationService();

  int _selectedFilter = 0;
  final List<String> _filters = ['Terrains', 'Coach', 'Tournois'];

  final Set<int> _payingIds = {};
  final Set<int> _evaluatedIds = {};
  final Set<int> _evaluatingIds = {};
  final Set<int> _evaluatedCoachIds = {};
  final Set<int> _evaluatingCoachIds = {};

  late Future<List<ReservationModel>> _reservationsFuture;
  late Future<List<SeanceModel>> _seancesFuture;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  void _chargerDonnees() {
    final token = ref.read(authProvider)?.token ?? '';
    _reservationsFuture = _reservationService.getMesReservations(token);
    _seancesFuture = _coachService.getMesSeances(token);
  }

  Future<void> _refresh() async {
    setState(_chargerDonnees);
  }

  @override
  Widget build(BuildContext context) {
    final token = ref.watch(authProvider)?.token ?? '';

    return Container(
      color: Colors.black,
      child: Column(
        children: [
          // ── Header noir ───────────────────────────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Historique',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Retrouvez toutes vos réservations',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  _buildFilters(),
                ],
              ),
            ),
          ),

          // ── Contenu blanc ─────────────────────────────────
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Text(
                          'Mes activités',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _filters[_selectedFilter],
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _refresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            if (_selectedFilter == 0)
                              _buildTerrains()
                            else if (_selectedFilter == 1)
                              _buildSeances()
                            else
                              _buildTournoisVide(),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Terrains ──────────────────────────────────────────────

  Widget _buildTerrains() {
    return FutureBuilder<List<ReservationModel>>(
      future: _reservationsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (snapshot.hasError) return _buildErreur(snapshot.error.toString());

        final reservations = snapshot.data ?? [];
        if (reservations.isEmpty) {
          return _buildVide(
            Icons.stadium_outlined,
            'Aucune réservation de terrain',
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: reservations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) =>
              _buildTerrainItem(reservations[index]),
        );
      },
    );
  }

  Widget _buildTerrainItem(ReservationModel r) {
    final statut = (r.statut ?? 'EN_ATTENTE').toUpperCase();
    final isConfirmee = statut == 'CONFIRMEE';
    final isPayee = r.paiementEffectue;
    final canPay = isConfirmee && !isPayee && r.id != null;

    // TEMPORAIRE : évaluation visible dès CONFIRMEE
    // À remplacer par : statut == 'TERMINEE'
    final canEvaluer = isConfirmee && r.id != null;
    final dejaEvalue = r.id != null && _evaluatedIds.contains(r.id);
    final isEvaluating = r.id != null && _evaluatingIds.contains(r.id);

    Color statutColor;
    Color statutBg;
    String statutLabel;

    if (isPayee) {
      statutColor = const Color(0xFF15803D);
      statutBg = const Color(0xFFDCFCE7);
      statutLabel = 'Payée';
    } else if (isConfirmee) {
      statutColor = Colors.blue;
      statutBg = Colors.blue.withOpacity(0.10);
      statutLabel = 'Confirmée';
    } else if (statut == 'REFUSEE' || statut == 'ANNULEE') {
      statutColor = AppColors.error;
      statutBg = AppColors.error.withOpacity(0.10);
      statutLabel = statut == 'REFUSEE' ? 'Refusée' : 'Annulée';
    } else {
      statutColor = Colors.orange;
      statutBg = Colors.orange.withOpacity(0.10);
      statutLabel = 'En attente';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: canPay
              ? AppColors.primary.withOpacity(0.3)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Ligne principale ───────────────────────────────
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.stadium,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.nomTerrain ?? 'Terrain #${r.terrainId}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          r.dateReservation,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${r.heureDebut.substring(0, 5)} - ${r.heureFin.substring(0, 5)}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statutBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statutLabel,
                  style: TextStyle(
                    color: statutColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          // ── Montant ────────────────────────────────────────
          if (r.montantTotal != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 13,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  '${r.montantTotal!.toInt()} FCFA',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],

          // ── Bouton Payer ───────────────────────────────────
          if (canPay) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _payingIds.contains(r.id)
                    ? null
                    : () => _showMethodePaiement(r),
                icon: _payingIds.contains(r.id)
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.payment, size: 18),
                label: Text(
                  _payingIds.contains(r.id)
                      ? 'Redirection...'
                      : 'Payer maintenant',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],

          // ── Section évaluation ─────────────────────────────
          if (canEvaluer) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 12),

            // Déjà évalué → affiche les étoiles
            if (dejaEvalue)
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Avis envoyé',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            // Pas encore évalué → bouton
            else
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isEvaluating
                      ? null
                      : () => _showEvaluationSheet(r),
                  icon: isEvaluating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.star_outline_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                  label: const Text(
                    'Laisser un avis',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: AppColors.primary.withOpacity(0.4)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ── Bottom sheet évaluation ───────────────────────────────

  void _showEvaluationSheet(ReservationModel reservation) {
    int noteSelectionnee = 0;
    final commentaireController = TextEditingController();
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.textPrimary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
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
                      color: AppColors.textSecondary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Titre
                const Text(
                  'Votre expérience',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reservation.nomTerrain ?? 'Terrain',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),

                // Étoiles
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (i) {
                      final etoile = i + 1;
                      return GestureDetector(
                        onTap: () =>
                            setSheetState(() => noteSelectionnee = etoile),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            etoile <= noteSelectionnee
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: AppColors.start,
                            size: 40,
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // Label note
                if (noteSelectionnee > 0) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _noteLabel(noteSelectionnee),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Commentaire facultatif
                TextField(
                  controller: commentaireController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Laisser un commentaire (facultatif)...',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.textPrimary,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),

                // Message d'erreur
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Boutons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Plus tard',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: noteSelectionnee == 0
                            ? null
                            : () async {
                                Navigator.pop(ctx);
                                await _envoyerEvaluation(
                                  reservation,
                                  noteSelectionnee,
                                  commentaireController.text.trim(),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade200,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Publier mon avis',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Envoi évaluation ──────────────────────────────────────

  Future<void> _envoyerEvaluation(
    ReservationModel reservation,
    int note,
    String commentaire,
  ) async {
    final token = ref.read(authProvider)?.token ?? '';
    final id = reservation.id!;

    setState(() => _evaluatingIds.add(id));

    try {
      await _evaluationService.evaluerTerrain(
        reservationId: id,
        note: note,
        commentaire: commentaire.isEmpty ? null : commentaire,
        token: token,
      );

      if (mounted) {
        setState(() => _evaluatedIds.add(id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.start),
                const SizedBox(width: 8),
                const Text('Merci pour votre avis !'),
              ],
            ),
            backgroundColor: const Color(0xFF15803D),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        // Si déjà évalué côté serveur, on marque localement aussi
        if (e.toString().contains('déjà évalué')) {
          setState(() => _evaluatedIds.add(id));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _evaluatingIds.remove(id));
    }
  }

  // ── Label note ────────────────────────────────────────────

  String _noteLabel(int note) {
    switch (note) {
      case 1:
        return 'Très mauvais';
      case 2:
        return 'Mauvais';
      case 3:
        return 'Correct';
      case 4:
        return 'Bien';
      case 5:
        return 'Excellent !';
      default:
        return '';
    }
  }

  // ── Paiement (inchangé) ───────────────────────────────────

  void _showMethodePaiement(ReservationModel reservation) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Choisir le mode de paiement',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            if (reservation.montantTotal != null)
              Text(
                'Montant : ${reservation.montantTotal!.toInt()} FCFA',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            const SizedBox(height: 24),
            _methodeItem(
              color: const Color(0xFF1B9AE4),
              logo: '🌊',
              label: 'Wave',
              sublabel: 'Payer via Wave Mobile Money',
              onTap: () {
                Navigator.pop(context);
                _lancerPaiement(reservation, 'WAVE');
              },
            ),
            const SizedBox(height: 12),
            _methodeItem(
              color: const Color(0xFFFF6600),
              logo: '🟠',
              label: 'Orange Money',
              sublabel: 'Payer via Orange Money',
              onTap: () {
                Navigator.pop(context);
                _lancerPaiement(reservation, 'ORANGE_MONEY');
              },
            ),
            const SizedBox(height: 12),
            _methodeItem(
              color: const Color(0xFF2ECC71),
              logo: '💵',
              label: 'Espèces',
              sublabel: 'Payer en espèces sur place',
              onTap: () {
                Navigator.pop(context);
                _confirmerEspeces(reservation);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmerEspeces(ReservationModel reservation) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Paiement en espèces'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vous allez déclarer un paiement en espèces sur place.'),
            const SizedBox(height: 12),
            if (reservation.montantTotal != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Montant à payer',
                      style: TextStyle(color: Colors.black54),
                    ),
                    Text(
                      '${reservation.montantTotal!.toInt()} FCFA',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Le gestionnaire devra confirmer la réception du paiement.',
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _initierEspeces(reservation);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  Future<void> _initierEspeces(ReservationModel reservation) async {
    final token = ref.read(authProvider)?.token ?? '';
    final id = reservation.id!;

    setState(() => _payingIds.add(id));

    try {
      await _paiementService.initierPaiementEspeces(
        reservationId: id,
        token: token,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.schedule, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('Paiement déclaré — en attente du gestionnaire'),
              ],
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        setState(() {}); // refresh UI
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
      if (mounted) setState(() => _payingIds.remove(id));
    }
  }

  Widget _methodeItem({
    required Color color,
    required String logo,
    required String label,
    required String sublabel,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(logo, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    sublabel,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _lancerPaiement(
    ReservationModel reservation,
    String methode,
  ) async {
    final token = ref.read(authProvider)?.token ?? '';
    final id = reservation.id!;

    setState(() => _payingIds.add(id));

    try {
      final paymentUrl = await _paiementService.payer(
        reservationId: id,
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
      if (mounted) setState(() => _payingIds.remove(id));
    }
  }

  void _showMethodePaiementCoach(SeanceModel seance) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Payer la séance',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            if (seance.montant != null)
              Text(
                'Montant : ${seance.montant!.toInt()} FCFA',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            const SizedBox(height: 24),
            _methodeItem(
              color: const Color(0xFF1B9AE4),
              logo: '🌊',
              label: 'Wave',
              sublabel: 'Payer via Wave Mobile Money',
              onTap: () {
                Navigator.pop(context);
                _lancerPaiementCoach(seance, 'WAVE');
              },
            ),
            const SizedBox(height: 12),
            _methodeItem(
              color: const Color(0xFFFF6600),
              logo: '🟠',
              label: 'Orange Money',
              sublabel: 'Payer via Orange Money',
              onTap: () {
                Navigator.pop(context);
                _lancerPaiementCoach(seance, 'ORANGE_MONEY');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _lancerPaiementCoach(SeanceModel seance, String methode) async {
    final token = ref.read(authProvider)?.token ?? '';
    final id = seance.id!;

    setState(() => _payingIds.add(id));

    try {
      final paymentUrl = await _paiementService.payerSeanceCoach(
        seanceCoachId: id,
        token: token,
        methode: methode,
      );
      final uri = Uri.parse(paymentUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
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
      if (mounted) setState(() => _payingIds.remove(id));
    }
  }

  // ── Évaluation coach ──────────────────────────────────────

  void _showEvaluationCoachSheet(SeanceModel seance) {
    int noteSelectionnee = 0;
    final commentaireController = TextEditingController();
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.textPrimary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textSecondary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Votre expérience avec le coach',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  seance.nomCoach ?? 'Coach #${seance.coachId}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (i) {
                      final etoile = i + 1;
                      return GestureDetector(
                        onTap: () =>
                            setSheetState(() => noteSelectionnee = etoile),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            etoile <= noteSelectionnee
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: AppColors.start,
                            size: 40,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                if (noteSelectionnee > 0) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _noteLabel(noteSelectionnee),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                TextField(
                  controller: commentaireController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Laisser un commentaire (facultatif)...',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.textPrimary,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Plus tard',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: noteSelectionnee == 0
                            ? null
                            : () async {
                                Navigator.pop(ctx);
                                await _envoyerEvaluationCoach(
                                  seance,
                                  noteSelectionnee,
                                  commentaireController.text.trim(),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade200,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Publier mon avis',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _envoyerEvaluationCoach(
    SeanceModel seance,
    int note,
    String commentaire,
  ) async {
    final token = ref.read(authProvider)?.token ?? '';
    final id = seance.id!;

    setState(() => _evaluatingCoachIds.add(id));

    try {
      await _evaluationService.evaluerCoach(
        seanceCoachId: id,
        note: note,
        commentaire: commentaire.isEmpty ? null : commentaire,
        token: token,
      );

      if (mounted) {
        setState(() => _evaluatedCoachIds.add(id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.start),
                const SizedBox(width: 8),
                const Text('Merci pour votre avis !'),
              ],
            ),
            backgroundColor: const Color(0xFF15803D),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        if (e.toString().contains('déjà évalué')) {
          setState(() => _evaluatedCoachIds.add(id));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _evaluatingCoachIds.remove(id));
    }
  }

  // ── Séances coach ─────────────────────────────────────────

  Widget _buildSeances() {
    return FutureBuilder<List<SeanceModel>>(
      future: _seancesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (snapshot.hasError) return _buildErreur(snapshot.error.toString());

        final seances = snapshot.data ?? [];
        if (seances.isEmpty) {
          return _buildVide(Icons.sports_outlined, 'Aucune séance coach');
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: seances.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) => _buildSeanceItem(seances[index]),
        );
      },
    );
  }

  Widget _buildSeanceItem(SeanceModel s) {
    final statut = (s.statut ?? 'EN_ATTENTE').toUpperCase();
    final isConfirmee = statut == 'CONFIRMEE';
    // Paiement coach = toujours après consommation
    // Bouton visible si confirmée et non payée
    // final canPay = isConfirmee && !(s.paiementEffectue ?? false) && s.id != null;
    // SeanceModel n'a pas paiementEffectue — on affiche le bouton si confirmée
    final canPay = isConfirmee && s.id != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: canPay
              ? AppColors.primary.withOpacity(0.3)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.sports, color: Colors.blue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.nomCoach ?? 'Coach #${s.coachId}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          s.dateSeance,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${_hm(s.heureDebut)} - ${_hm(s.heureFin)}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _statutColor(s.statut).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statutLabel(s.statut),
                  style: TextStyle(
                    color: _statutColor(s.statut),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          // Montant
          if (s.montant != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 13,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  '${s.montant!.toInt()} FCFA',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],

          // Bouton Payer après consommation
          if (canPay) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _payingIds.contains(s.id)
                    ? null
                    : () => _showMethodePaiementCoach(s),
                icon: _payingIds.contains(s.id)
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.payment, size: 18),
                label: Text(
                  _payingIds.contains(s.id)
                      ? 'Redirection...'
                      : 'Payer la séance',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],

          // Section évaluation coach
          if (isConfirmee && s.id != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 12),
            if (_evaluatedCoachIds.contains(s.id!))
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Avis envoyé',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _evaluatingCoachIds.contains(s.id!)
                      ? null
                      : () => _showEvaluationCoachSheet(s),
                  icon: _evaluatingCoachIds.contains(s.id!)
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.star_outline_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                  label: const Text(
                    'Évaluer le coach',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: AppColors.primary.withOpacity(0.4)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────

  String _statutLabel(String? statut) {
    switch (statut) {
      case 'CONFIRMEE':
        return 'Confirmée';
      case 'ANNULEE':
        return 'Annulée';
      case 'REFUSEE':
        return 'Refusée';
      default:
        return 'En attente';
    }
  }

  Color _statutColor(String? statut) {
    switch (statut) {
      case 'CONFIRMEE':
        return const Color(0xFF15803D);
      case 'ANNULEE':
      case 'REFUSEE':
        return AppColors.error;
      default:
        return Colors.orange;
    }
  }

  String _hm(String time) => time.length >= 5 ? time.substring(0, 5) : time;

  Widget _buildTournoisVide() =>
      _buildVide(Icons.emoji_events_outlined, 'Aucun tournoi rejoint');

  Widget _buildFilters() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final selected = _selectedFilter == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: selected
                      ? AppColors.primary
                      : Colors.white.withOpacity(0.08),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _filters[index],
                style: TextStyle(
                  color: selected ? Colors.white : Colors.grey.shade400,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVide(IconData icon, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.grey.shade500, size: 42),
          ),
          const SizedBox(height: 18),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErreur(String message) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 52),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.error),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => setState(() {}),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}
