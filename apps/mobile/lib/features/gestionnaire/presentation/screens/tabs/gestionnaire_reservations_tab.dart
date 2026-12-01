import 'package:flutter/material.dart';

import '../../../../../core/models/paiement_model.dart';
import '../../../../../core/models/reservation_model.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/services/paiement_service.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../widgets/gestionnaire_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GestionnaireReservationsTab extends ConsumerStatefulWidget {
  final List<ReservationModel> reservations;
  final bool isLoading;
  final int? updatingReservationId;
  final Future<void> Function() onRefresh;
  final void Function(ReservationModel reservation, String statut)
  onUpdateStatut;

  const GestionnaireReservationsTab({
    super.key,
    required this.reservations,
    required this.isLoading,
    required this.updatingReservationId,
    required this.onRefresh,
    required this.onUpdateStatut,
  });

  @override
  ConsumerState<GestionnaireReservationsTab> createState() =>
      _GestionnaireReservationsTabState();
}

class _GestionnaireReservationsTabState
    extends ConsumerState<GestionnaireReservationsTab> {
  final _paiementService = PaiementService();

  // IDs des réservations en cours d'encaissement
  final Set<int> _encaissementEnCours = {};

  @override
  Widget build(BuildContext context) {
    final sortedReservations = [...widget.reservations]
      ..sort((a, b) {
        final priority = _reservationPriority(
          a,
        ).compareTo(_reservationPriority(b));
        if (priority != 0) return priority;
        return '${b.dateReservation}${b.heureDebut}'.compareTo(
          '${a.dateReservation}${a.heureDebut}',
        );
      });

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          SectionTitle(
            title: 'Demandes clients',
            actionLabel: 'Actualiser',
            icon: Icons.refresh,
            onAction: widget.onRefresh,
          ),
          const SizedBox(height: 14),
          if (widget.isLoading && widget.reservations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (widget.reservations.isEmpty)
            const EmptyState(
              icon: Icons.assignment_outlined,
              title: 'Aucune demande client',
              message:
                  'Les nouvelles demandes de reservation apparaitront ici.',
            )
          else
            ...sortedReservations.map(_buildReservationCard),
        ],
      ),
    );
  }

  // ─── Priorité d'affichage ─────────────────────────────────────────────────
  // EN_ATTENTE en premier, puis CONFIRMEE non payée, puis le reste

  int _reservationPriority(ReservationModel r) {
    final statut = (r.statut ?? 'EN_ATTENTE').toUpperCase();
    if (statut == 'EN_ATTENTE' || statut.isEmpty) return 0;
    // Confirmée mais pas encore payée → priorité 1 (à encaisser)
    if (statut == 'CONFIRMEE' && !r.paiementEffectue) return 1;
    // Confirmée et payée → priorité 2
    if (statut == 'CONFIRMEE' && r.paiementEffectue) return 2;
    return 3;
  }

  // ─── Carte réservation ────────────────────────────────────────────────────

  Widget _buildReservationCard(ReservationModel reservation) {
    final statut = (reservation.statut ?? 'EN_ATTENTE').toUpperCase();
    final enAttente = statut == 'EN_ATTENTE' || statut.isEmpty;
    final confirmee = statut == 'CONFIRMEE';
    final peutEncaisser =
        confirmee && !reservation.paiementEffectue && reservation.id != null;
    final isUpdating = widget.updatingReservationId == reservation.id;
    final isEncaissant = _encaissementEnCours.contains(reservation.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          // Bordure orange si paiement en attente d'encaissement
          color: peutEncaisser
              ? Colors.orange.withOpacity(0.4)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Ligne principale ───────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reservation.nomTerrain ??
                          'Terrain #${reservation.terrainId}',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reservation.nomClient ?? 'Client non renseigné',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              ReservationStatusBadge(statut: reservation.statut),
            ],
          ),
          const SizedBox(height: 12),

          // ── Infos (date, heure, montant) ───────────────────
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              InfoPill(
                icon: Icons.calendar_today_outlined,
                label: reservation.dateReservation,
              ),
              InfoPill(
                icon: Icons.access_time,
                label: _heuresLabel(reservation),
              ),
              InfoPill(
                icon: Icons.payments_outlined,
                label: _montantLabel(reservation.montantTotal),
              ),
            ],
          ),

          // ── Localisation ───────────────────────────────────
          if (reservation.localisationTerrain != null &&
              reservation.localisationTerrain!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Colors.grey.shade500,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    reservation.localisationTerrain!,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // ── Badge paiement en attente ──────────────────────
          if (peutEncaisser) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule, color: Colors.orange, size: 14),
                  const SizedBox(width: 6),
                  const Text(
                    'Paiement en attente',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Badge payé ─────────────────────────────────────
          if (confirmee && reservation.paiementEffectue) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF15803D).withOpacity(0.3),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: Color(0xFF15803D),
                    size: 14,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Payé',
                    style: TextStyle(
                      color: Color(0xFF15803D),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Boutons action ─────────────────────────────────
          Row(
            children: [
              // Refuser / Accepter (si EN_ATTENTE)
              if (enAttente) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isUpdating
                        ? null
                        : () => widget.onUpdateStatut(reservation, 'REFUSEE'),
                    icon: isUpdating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.close),
                    label: const Text('Refuser'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isUpdating
                        ? null
                        : () => widget.onUpdateStatut(reservation, 'CONFIRMEE'),
                    icon: isUpdating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: const Text('Accepter'),
                  ),
                ),
              ],

              // Encaisser (si CONFIRMEE et non payée)
              if (peutEncaisser)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isEncaissant
                        ? null
                        : () => _showEncaissementSheet(reservation),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: isEncaissant
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.point_of_sale_outlined, size: 18),
                    label: Text(isEncaissant ? 'Encaissement...' : 'Encaisser'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Bottom sheet encaissement ────────────────────────────────────────────

  void _showEncaissementSheet(ReservationModel reservation) {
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
            // Handle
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
              'Encaisser le paiement',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),

            // Infos client + montant
            Text(
              reservation.nomClient ?? 'Client',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            if (reservation.montantTotal != null)
              Text(
                '${reservation.montantTotal!.toInt()} FCFA',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            const SizedBox(height: 24),

            // Méthodes
            _methodeEncaissement(
              emoji: '💵',
              label: 'Espèces',
              sublabel: 'Le client remet le montant en main propre',
              color: const Color(0xFF2ECC71),
              onTap: () {
                Navigator.pop(context);
                _encaisser(reservation, 'ESPECES');
              },
            ),
            const SizedBox(height: 10),
            _methodeEncaissement(
              emoji: '🌊',
              label: 'Wave',
              sublabel: 'Le client envoie via Wave Mobile Money',
              color: const Color(0xFF1B9AE4),
              onTap: () {
                Navigator.pop(context);
                _encaisser(reservation, 'WAVE');
              },
            ),
            const SizedBox(height: 10),
            _methodeEncaissement(
              emoji: '🟠',
              label: 'Orange Money',
              sublabel: 'Le client envoie via Orange Money',
              color: const Color(0xFFFF6600),
              onTap: () {
                Navigator.pop(context);
                _encaisser(reservation, 'ORANGE_MONEY');
              },
            ),
            const SizedBox(height: 10),

            // Annuler
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Annuler',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Logique encaissement ─────────────────────────────────────────────────

  Future<void> _encaisser(ReservationModel reservation, String methode) async {
    final id = reservation.id!;
    final token = ref.read(authProvider)?.token ?? '';

    setState(() => _encaissementEnCours.add(id));

    try {
      // Étape 1 + 2 chaînées dans PaiementService.encaisser()
      await _paiementService.encaisser(
        reservationId: id,
        methode: methode,
        token: token,
      );

      if (mounted) {
        _showEncaissementSucces(reservation, methode);
        // Rafraîchit la liste pour mettre à jour paiementEffectue
        await widget.onRefresh();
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
      if (mounted) setState(() => _encaissementEnCours.remove(id));
    }
  }

  // ─── Dialog succès encaissement ───────────────────────────────────────────

  void _showEncaissementSucces(ReservationModel reservation, String methode) {
    final methodeLabel = methode == 'ESPECES'
        ? 'Espèces'
        : methode == 'WAVE'
        ? 'Wave'
        : 'Orange Money';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF15803D),
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Paiement encaissé !',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Réglé en $methodeLabel',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 16),

              // Récap
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoLine('Client', reservation.nomClient ?? 'Client'),
                    const SizedBox(height: 6),
                    _infoLine('Terrain', reservation.nomTerrain ?? 'Terrain'),
                    const SizedBox(height: 6),
                    _infoLine(
                      'Créneau',
                      '${_formatTime(reservation.heureDebut)} - ${_formatTime(reservation.heureFin)}',
                    ),
                    if (reservation.montantTotal != null) ...[
                      const SizedBox(height: 6),
                      _infoLine(
                        'Montant',
                        '${reservation.montantTotal!.toInt()} FCFA',
                        highlight: true,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Fermer',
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

  // ─── Widget méthode encaissement ──────────────────────────────────────────

  Widget _methodeEncaissement({
    required String emoji,
    required String label,
    required String sublabel,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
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

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Widget _infoLine(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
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

  String _heuresLabel(ReservationModel r) =>
      '${_formatTime(r.heureDebut)} - ${_formatTime(r.heureFin)}';

  String _formatTime(String t) => t.length >= 5 ? t.substring(0, 5) : t;

  String _montantLabel(double? value) => '${(value ?? 0).round()} FCFA';
}
