import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/services/coach_service.dart';
import '../../../../../core/models/coach_model.dart';

class AccueilCoachTab extends ConsumerWidget {
  const AccueilCoachTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final token = user?.token ?? '';

    return FutureBuilder<List<SeanceModel>>(
      future: CoachService().getMesSeancesCoach(token),
      builder: (context, snapshot) {
        final seances = snapshot.data ?? [];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        final now = DateTime.now();
        final today = seances.where((s) {
          try {
            final d = DateTime.parse(s.dateSeance);
            return d.year == now.year &&
                d.month == now.month &&
                d.day == now.day;
          } catch (_) {
            return false;
          }
        }).length;

        final upcoming = seances.where((s) {
          try {
            return !DateTime.parse(
              s.dateSeance,
            ).isBefore(DateTime(now.year, now.month, now.day));
          } catch (_) {
            return true;
          }
        }).toList()..sort((a, b) => a.dateSeance.compareTo(b.dateSeance));

        if (snapshot.hasError) {
          debugPrint('Erreur chargement séances: ${snapshot.error}');
          debugPrint('StackTrace: ${snapshot.stackTrace}');
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Bienvenue ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour,',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user?.prenom ?? ''} ${user?.nom ?? ''} 👋',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Stat cards ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Row(
                  children: [
                    _statCard(
                      icon: Icons.today_outlined,
                      label: "Aujourd'hui",
                      value: isLoading ? '...' : '$today',
                      margin: const EdgeInsets.only(right: 10),
                    ),
                    _statCard(
                      icon: Icons.sports_outlined,
                      label: 'Total séances',
                      value: isLoading ? '...' : '${seances.length}',
                      margin: const EdgeInsets.only(right: 10),
                    ),
                    _statCard(
                      icon: Icons.payments_outlined,
                      label: 'Revenus',
                      value: isLoading ? '...' : _totalRevenus(seances),
                    ),
                  ],
                ),
              ),

              // ── Section blanche arrondie ───────────────────────
              Container(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height * 0.5,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Prochaines séances',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          if (upcoming.isNotEmpty)
                            Text(
                              '${upcoming.length} à venir',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    else if (snapshot.hasError)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.grey,
                                size: 36,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                snapshot.error.toString(),
                                style: const TextStyle(color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (upcoming.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_busy,
                                color: Colors.grey,
                                size: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Aucune séance à venir',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Ajoutez vos disponibilités pour\nrecevoir des réservations',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: upcoming.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, color: Color(0xFFEEEEEE)),
                        itemBuilder: (context, i) => _seanceItem(upcoming[i]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    EdgeInsets margin = EdgeInsets.zero,
  }) {
    return Expanded(
      child: Container(
        margin: margin,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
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

  Widget _seanceItem(SeanceModel seance) {
    String dateBadge = '';
    try {
      final d = DateTime.parse(seance.dateSeance);
      const joursShort = ['', 'LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'];
      dateBadge = '${joursShort[d.weekday]}\n${d.day}';
    } catch (_) {}

    Color statutColor;
    Color statutBg;
    String statutLabel;
    switch (seance.statut) {
      case 'CONFIRMEE':
        statutColor = Colors.greenAccent;
        statutBg = const Color(0xFF1A3A2A);
        statutLabel = 'Confirmée';
        break;
      case 'ANNULEE':
        statutColor = AppColors.error;
        statutBg = AppColors.error.withOpacity(0.12);
        statutLabel = 'Annulée';
        break;
      default:
        statutColor = Colors.orange;
        statutBg = Colors.orange.withOpacity(0.12);
        statutLabel = 'En attente';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          // Badge date
          Container(
            width: 48,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                dateBadge,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Infos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seance.nomClient ?? 'Client',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${_hm(seance.heureDebut)} → ${_hm(seance.heureFin)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                if (seance.montant != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${seance.montant!.toInt()} FCFA',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Badge statut
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
    );
  }

  String _hm(String time) => time.length >= 5 ? time.substring(0, 5) : time;

  String _totalRevenus(List<SeanceModel> seances) {
    final total = seances
        .where((s) => s.statut == 'CONFIRMEE' && s.montant != null)
        .fold<double>(0, (sum, s) => sum + s.montant!);
    if (total >= 1000) return '${(total / 1000).toStringAsFixed(0)}k';
    return '${total.toInt()}';
  }
}
