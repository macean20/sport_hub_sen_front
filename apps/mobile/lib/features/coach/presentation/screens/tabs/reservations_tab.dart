import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/services/coach_service.dart';
import '../../../../../core/models/coach_model.dart';
import '../../../../../constants/api_constants.dart';
import '../../../../../core/services/paiement_service.dart';
import '../../../../../core/models/paiement_model.dart';

class ReservationsCoachTab extends ConsumerStatefulWidget {
  const ReservationsCoachTab({super.key});

  @override
  ConsumerState<ReservationsCoachTab> createState() =>
      _ReservationsCoachTabState();
}

class _ReservationsCoachTabState extends ConsumerState<ReservationsCoachTab> {
  String _filter = 'toutes';
  List<SeanceModel> _seances = [];
  bool _loading = true;
  String? _error;

  final _paiementService = PaiementService();
  final Set<int> _encaissementEnCours = {};

  @override
  void initState() {
    super.initState();
    _loadSeances();
  }

  // Future<void> _confirmerReceptionEspeces(SeanceModel seance) async {
  //   // Dialog de confirmation avant d'encaisser
  //   final confirmed = await showDialog<bool>(
  //     context: context,
  //     builder: (ctx) => AlertDialog(
  //       backgroundColor: AppColors.surface,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //       title: const Text(
  //         'Confirmer la réception ?',
  //         style: TextStyle(color: Colors.white, fontSize: 16),
  //       ),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             'Client : ${seance.nomClient ?? 'Client'}',
  //             style: const TextStyle(color: AppColors.textSecondary),
  //           ),
  //           if (seance.montant != null) ...[
  //             const SizedBox(height: 8),
  //             Container(
  //               padding: const EdgeInsets.all(12),
  //               decoration: BoxDecoration(
  //                 color: const Color(0xFF2ECC71).withOpacity(0.08),
  //                 borderRadius: BorderRadius.circular(10),
  //               ),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   const Text(
  //                     'Montant reçu',
  //                     style: TextStyle(color: AppColors.textSecondary),
  //                   ),
  //                   Text(
  //                     '${seance.montant!.toInt()} FCFA',
  //                     style: const TextStyle(
  //                       color: Color(0xFF2ECC71),
  //                       fontWeight: FontWeight.bold,
  //                       fontSize: 16,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(ctx, false),
  //           child: const Text(
  //             'Annuler',
  //             style: TextStyle(color: AppColors.textSecondary),
  //           ),
  //         ),
  //         ElevatedButton(
  //           onPressed: () => Navigator.pop(ctx, true),
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: const Color(0xFF2ECC71),
  //             foregroundColor: Colors.white,
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //           ),
  //           child: const Text('Confirmer'),
  //         ),
  //       ],
  //     ),
  //   );

  //   if (confirmed != true || seance.id == null) return;

  //   final token = ref.read(authProvider)?.token ?? '';
  //   setState(() => _encaissementEnCours.add(seance.id!));

  //   try {
  //     await _paiementService.encaisserSeanceCoach(
  //       seanceCoachId: seance.id!,
  //       token: token,
  //       methode: 'ESPECES',
  //     );

  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: const Row(
  //             children: [
  //               Icon(Icons.check_circle, color: Colors.white, size: 18),
  //               SizedBox(width: 8),
  //               Text('Paiement confirmé !'),
  //             ],
  //           ),
  //           backgroundColor: const Color(0xFF2ECC71),
  //           behavior: SnackBarBehavior.floating,
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //         ),
  //       );
  //       _loadSeances();
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text(e.toString()),
  //           backgroundColor: AppColors.error,
  //         ),
  //       );
  //     }
  //   } finally {
  //     if (mounted) setState(() => _encaissementEnCours.remove(seance.id!));
  //   }
  // }

  Future<void> _confirmerReceptionEspeces(SeanceModel seance) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Confirmer la réception ?',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Client : ${seance.nomClient ?? 'Client'}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (seance.montant != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Montant reçu',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    Text(
                      '${seance.montant!.toInt()} FCFA',
                      style: const TextStyle(
                        color: Color(0xFF2ECC71),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Encaisser'),
          ),
        ],
      ),
    );

    if (confirmed != true || seance.id == null) return;

    final token = ref.read(authProvider)?.token ?? '';
    setState(() => _encaissementEnCours.add(seance.id!));

    try {
      // Étape 1 : créer le paiement ESPECE côté coach
      final paiement = await _paiementService.initierPaiementEspecesCoach(
        seanceCoachId: seance.id!,
        token: token,
      );

      // Étape 2 : valider immédiatement avec le transactionId
      if (paiement.transactionId.isEmpty) {
        throw 'Aucun identifiant de transaction reçu';
      }

      await _paiementService.validerEspeces(
        transactionId: paiement.transactionId,
        token: token,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('Paiement encaissé et validé !'),
              ],
            ),
            backgroundColor: const Color(0xFF2ECC71),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        _loadSeances();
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
      if (mounted) setState(() => _encaissementEnCours.remove(seance.id!));
    }
  }

  Future<void> _loadSeances() async {
    final token = ref.read(authProvider)?.token ?? '';
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final seances = await CoachService().getMesSeancesCoach(token);
      seances.sort((a, b) => b.dateSeance.compareTo(a.dateSeance));
      setState(() {
        _seances = seances;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _updateStatut(SeanceModel seance, String action) async {
    final token = ref.read(authProvider)?.token ?? '';
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      await dio.put(
        '/api/seances/${seance.id}/$action',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            action == 'accepter' ? 'Séance acceptée ✓' : 'Séance refusée',
          ),
          backgroundColor: action == 'accepter'
              ? AppColors.success
              : AppColors.error,
        ),
      );
      _loadSeances();
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ?? 'Une erreur est survenue';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    }
  }

  void _confirmerRefus(SeanceModel seance) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Refuser la séance ?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Voulez-vous vraiment refuser la séance de ${seance.nomClient ?? 'ce client'} ?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _updateStatut(seance, 'refuser');
            },
            child: const Text(
              'Refuser',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  List<SeanceModel> get _filteredSeances {
    final now = DateTime.now();
    switch (_filter) {
      case 'en_attente':
        return _seances.where((s) => s.isEnAttente).toList();
      case 'confirmees':
        return _seances.where((s) => s.isConfirmee).toList();
      case 'passees':
        return _seances.where((s) {
          try {
            return DateTime.parse(s.dateSeance).isBefore(now);
          } catch (_) {
            return false;
          }
        }).toList();
      default:
        return _seances;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enAttente = _seances.where((s) => s.isEnAttente).length;

    return Column(
      children: [
        // ── Badge en attente ──────────────────────────────────
        if (enAttente > 0)
          Container(
            width: double.infinity,
            color: AppColors.primary.withOpacity(0.12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_active,
                  color: AppColors.primary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  '$enAttente demande${enAttente > 1 ? 's' : ''} en attente de réponse',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

        // ── Filtres ───────────────────────────────────────────
        _buildFilters(),

        // ── Liste ─────────────────────────────────────────────
        Expanded(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : _error != null
              ? _buildError()
              : _filteredSeances.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  onRefresh: _loadSeances,
                  color: AppColors.primary,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredSeances.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) =>
                        _buildCard(_filteredSeances[i]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    final filters = [
      {'key': 'toutes', 'label': 'Toutes'},
      {'key': 'en_attente', 'label': 'En attente'},
      {'key': 'confirmees', 'label': 'Confirmées'},
      {'key': 'passees', 'label': 'Passées'},
    ];

    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final selected = _filter == f['key'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f['key']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    f['label']!,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.textSecondary,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCard(SeanceModel seance) {
    // Date formatée
    String dateFormatted = seance.dateSeance;
    String dateBadge = '';
    bool isPast = false;
    try {
      final d = DateTime.parse(seance.dateSeance);
      isPast = d.isBefore(DateTime.now());
      const joursShort = ['', 'LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'];
      const mois = [
        '',
        'jan',
        'fév',
        'mar',
        'avr',
        'mai',
        'jun',
        'jul',
        'aoû',
        'sep',
        'oct',
        'nov',
        'déc',
      ];
      dateFormatted = '${d.day} ${mois[d.month]} ${d.year}';
      dateBadge = '${joursShort[d.weekday]}\n${d.day}';
    } catch (_) {}

    // Couleurs statut
    Color statutColor;
    Color statutBg;
    String statutLabel;
    switch (seance.statut) {
      case 'CONFIRMEE':
        statutColor = Colors.greenAccent;
        statutBg = const Color(0xFF1A3A2A);
        statutLabel = 'Confirmée';
        break;
      case 'REFUSEE':
      case 'ANNULEE':
        statutColor = AppColors.error;
        statutBg = AppColors.error.withOpacity(0.12);
        statutLabel = seance.statut == 'REFUSEE' ? 'Refusée' : 'Annulée';
        break;
      default:
        statutColor = Colors.orange;
        statutBg = Colors.orange.withOpacity(0.15);
        statutLabel = 'En attente';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: seance.isEnAttente
              ? Colors.orange.withOpacity(0.4)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── En-tête : client + statut ─────────────────────
          Row(
            children: [
              // Avatar client
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withOpacity(0.2),
                child: Text(
                  (seance.nomClient ?? 'C').substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      seance.nomClient ?? 'Client',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      dateFormatted,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge statut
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
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF3A3A3A), height: 1),
          const SizedBox(height: 12),

          // ── Détails ───────────────────────────────────────
          Row(
            children: [
              _infoChip(
                icon: Icons.access_time,
                label: '${_hm(seance.heureDebut)} → ${_hm(seance.heureFin)}',
              ),
              const SizedBox(width: 12),
              if (seance.montant != null)
                _infoChip(
                  icon: Icons.payments_outlined,
                  label: '${seance.montant!.toInt()} FCFA',
                ),
            ],
          ),

          // ── Paiement espèces en attente ───────────────────────
          // Visible si confirmée (le client a choisi espèces)
          if (seance.isConfirmee) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule, color: Colors.orange, size: 14),
                  SizedBox(width: 6),
                  Text(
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
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _confirmerReceptionEspeces(seance),
                icon: const Icon(Icons.payments_outlined, size: 16),
                label: const Text('Confirmer réception espèces'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],

          // ── Boutons accepter/refuser (seulement si en attente) ──
          if (seance.isEnAttente && !isPast) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmerRefus(seance),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Refuser'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _updateStatut(seance, 'accepter'),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Accepter'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip({required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    final messages = {
      'en_attente': 'Aucune demande en attente',
      'confirmees': 'Aucune séance confirmée',
      'passees': 'Aucune séance passée',
      'toutes': 'Aucune séance pour le moment',
    };
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            color: AppColors.textSecondary,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            messages[_filter] ?? 'Aucune séance',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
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
            onPressed: _loadSeances,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  String _hm(String time) => time.length >= 5 ? time.substring(0, 5) : time;
}
