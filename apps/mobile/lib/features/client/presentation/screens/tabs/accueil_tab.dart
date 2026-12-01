import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/services/terrain_service.dart';
import '../../../../../core/services/coach_service.dart';
import '../../../../../core/models/terrain_model.dart';
import '../../../../../core/models/coach_model.dart';
import '../../../../../shared/widgets/reservation_bottom_sheet.dart';
import '../../../../../shared/widgets/seance_bottom_sheet.dart';
import '../../../../../core/services/reservation_service.dart';

// class AccueilTab extends ConsumerStatefulWidget {
//   const AccueilTab({super.key});

//   @override
//   ConsumerState<AccueilTab> createState() => _AccueilTabState();
// }

class AccueilTab extends ConsumerStatefulWidget {
  final VoidCallback? onNavigateToTerrains;
  final VoidCallback? onNavigateToCoach;

  const AccueilTab({
    super.key,
    this.onNavigateToTerrains,
    this.onNavigateToCoach,
  });

  @override
  ConsumerState<AccueilTab> createState() => _AccueilTabState();
}

// =============================================================== 1

class _AccueilTabState extends ConsumerState<AccueilTab> {
  int _selectedFilter = 0;
  final List<String> _filters = ['Tous', 'FOOT', 'BASKET', 'TENNIS'];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final token = user?.token ?? '';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Stat cards ──────────────────────────────────────────
          _buildStatCards(),

          // ── Section blanche arrondie ────────────────────────────
          Container(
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

                // ── Terrains proches ─────────────────────────────
                // _buildSectionHeader('Terrains proches'),
                _buildSectionHeader(
                  'Terrains proches',
                  onVoirTout: widget.onNavigateToTerrains,
                ),
                const SizedBox(height: 12),
                _buildFilters(),
                const SizedBox(height: 16),
                _buildTerrainsCarousel(token),
                const SizedBox(height: 28),

                // ── Coachs recommandés ───────────────────────────
                // _buildSectionHeader('Coachs recommandés'),
                _buildSectionHeader(
                  'Coachs recommandés',
                  onVoirTout: widget.onNavigateToCoach,
                ),
                const SizedBox(height: 8),
                _buildCoachList(token),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Stat cards ────────────────────────────────────────────────────────────

  // Widget _buildStatCards() {
  //   final stats = [
  //     {'icon': Icons.grid_view_rounded, 'label': 'terrains'},
  //     {'icon': Icons.person_outline, 'label': 'coachs'},
  //     {'icon': Icons.emoji_events_outlined, 'label': 'tournois'},
  //   ];

  //   return Padding(
  //     padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
  //     child: Row(
  //       children: stats.asMap().entries.map((entry) {
  //         final i = entry.key;
  //         final card = entry.value;
  //         return Expanded(
  //           child: Container(
  //             margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
  //             padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
  //             decoration: BoxDecoration(
  //               color: AppColors.surface,
  //               borderRadius: BorderRadius.circular(14),
  //             ),
  //             child: Row(
  //               children: [
  //                 Icon(
  //                   card['icon'] as IconData,
  //                   color: AppColors.primary,
  //                   size: 22,
  //                 ),
  //                 const SizedBox(width: 6),
  //                 Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     const Text(
  //                       '25',
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 15,
  //                       ),
  //                     ),
  //                     Text(
  //                       card['label'] as String,
  //                       style: const TextStyle(
  //                         color: AppColors.textSecondary,
  //                         fontSize: 10,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //         );
  //       }).toList(),
  //     ),
  //   );
  // }

  Widget _buildStatCards() {
    final token = ref.watch(authProvider)?.token ?? '';

    final stats = [
      {
        'icon': Icons.grid_view_rounded,
        'label': 'terrains',
        'future': ReservationService().getMesReservations(token),
      },
      {
        'icon': Icons.person_outline,
        'label': 'coachs',
        'future': CoachService().getMesSeances(token),
      },
      {
        'icon': Icons.emoji_events_outlined,
        'label': 'tournois',
        'future': Future.value(<dynamic>[]),
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Row(
        children: stats.asMap().entries.map((entry) {
          final i = entry.key;
          final card = entry.value;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: FutureBuilder<List<dynamic>>(
                future: card['future'] as Future<List<dynamic>>,
                builder: (context, snapshot) {
                  return Row(
                    children: [
                      Icon(
                        card['icon'] as IconData,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            snapshot.connectionState == ConnectionState.waiting
                                ? '...'
                                : '${snapshot.data?.length ?? 0}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            card['label'] as String,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Section header ────────────────────────────────────────────────────────

  // Widget _buildSectionHeader(String title) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 16),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Text(
  //           title,
  //           style: const TextStyle(
  //             color: Colors.black,
  //             fontWeight: FontWeight.bold,
  //             fontSize: 17,
  //           ),
  //         ),
  //         Text(
  //           'Voir tout',
  //           style: TextStyle(
  //             color: AppColors.primary,
  //             fontWeight: FontWeight.w600,
  //             fontSize: 13,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _buildSectionHeader(String title, {VoidCallback? onVoirTout}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          GestureDetector(
            onTap: onVoirTout,
            child: Text(
              'Voir tout',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
  // ── Filtres ───────────────────────────────────────────────────────────────

  Widget _buildFilters() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selected = _selectedFilter == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.grey.shade300,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                _filters[index],
                style: TextStyle(
                  color: selected ? Colors.white : Colors.grey.shade600,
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

  // ── Carousel terrains ─────────────────────────────────────────────────────

  Widget _buildTerrainsCarousel(String token) {
    return FutureBuilder<List<TerrainModel>>(
      future: TerrainService().getTerrains(token),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 180,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox(
            height: 180,
            child: Center(
              child: Text(
                'Aucun terrain disponible',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        // Filtre selon le type sélectionné
        final terrains = _selectedFilter == 0
            ? snapshot.data!
            : snapshot.data!
                  .where((t) => t.type == _filters[_selectedFilter])
                  .toList();

        if (terrains.isEmpty) {
          return const SizedBox(
            height: 180,
            child: Center(
              child: Text(
                'Aucun terrain pour ce type',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: terrains.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _buildTerrainCard(terrains[index]),
          ),
        );
      },
    );
  }

  Widget _buildTerrainCard(TerrainModel terrain) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ReservationBottomSheet(terrain: terrain),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 220,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image ou placeholder
              terrain.imageUrl != null
                  ? Image.network(
                      terrain.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _terrainPlaceholder(),
                    )
                  : _terrainPlaceholder(),

              // Dégradé
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                    ],
                  ),
                ),
              ),

              // Contenu
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            terrain.nom,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.favorite_border,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.white70,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          terrain.localisation,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${terrain.prixHeure.toInt()} FCFA/h',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              terrain.type,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _terrainPlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: const Center(
        child: Icon(Icons.stadium_outlined, color: Colors.grey, size: 40),
      ),
    );
  }

  // ── Liste coachs ──────────────────────────────────────────────────────────

  Widget _buildCoachList(String token) {
    return FutureBuilder<List<CoachModel>>(
      future: CoachService().getCoachs(token),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 100,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox(
            height: 80,
            child: Center(
              child: Text(
                'Aucun coach disponible',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) =>
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
          itemBuilder: (context, index) =>
              _buildCoachItem(snapshot.data![index]),
        );
      },
    );
  }

  Widget _buildCoachItem(CoachModel coach) {
    // Couleurs alternées pour les avatars
    final colors = [
      const Color(0xFFFF8C42),
      const Color(0xFF4267B2),
      const Color(0xFF2ECC71),
      const Color(0xFF27AE60),
    ];
    final color = colors[coach.id % colors.length];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 22,
            backgroundColor: color,
            backgroundImage:
                coach.imageUrl != null && coach.imageUrl!.isNotEmpty
                ? NetworkImage(coach.imageUrl!)
                : null,
            child: coach.imageUrl == null || coach.imageUrl!.isEmpty
                ? Text(
                    coach.prenom.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),

          // Nom + prix
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${coach.prenom} ${coach.nom}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${coach.tarif.toInt()} FCFA/h',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),

          // Badge rating + bouton réserver
          GestureDetector(
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SeanceBottomSheet(coach: coach),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF1A3A2A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 13),
                  const SizedBox(width: 4),
                  Text(
                    '${coach.noteMoyenne}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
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
}
