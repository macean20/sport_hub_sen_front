import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';

class TournoisTab extends StatefulWidget {
  const TournoisTab({super.key});

  @override
  State<TournoisTab> createState() => _TournoisTabState();
}

class _TournoisTabState extends State<TournoisTab> {
  int _selectedFilter = 0;
  final List<String> _filters = ['Terrains', 'Coach', 'Tournois'];

  final List<Map<String, dynamic>> _sports = [
    {
      'label': 'FOOTBALL',
      'image': '',
    },
    {
      'label': 'BASKETBALL',
      'image': '',
    },
    {
      'label': 'TENNIS',
      'image': 'https://images.unsplash.com/photo-1622163642998-1ea32b0bbc67?w=400',
    },
  ];

  final List<Map<String, dynamic>> _tournois = [
    {
      'name': 'Coupe Ramadan 2026',
      'type': 'Football 11x11',
      'dateDebut': '15 mai 2026',
      'lieu': 'Iba Mar Diop',
      'format': '32 équipes',
      'frais': '25 000 FCFA',
      'inscrits': 22,
      'total': 32,
      'status': 'Ouvert',
    },
    {
      'name': 'Coupe Ramadan 2026',
      'type': 'Football 11x11',
      'dateDebut': '15 mai 2026',
      'lieu': 'Iba Mar Diop',
      'format': '32 équipes',
      'frais': '25 000 FCFA',
      'inscrits': 22,
      'total': 32,
      'status': 'Ouvert',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // ── Carousel sport en haut (fond image) ──────────────────
          SizedBox(
            height: 200,
            child: PageView.builder(
              itemCount: _sports.length,
              controller: PageController(viewportFraction: 0.75),
              itemBuilder: (context, index) {
                final sport = _sports[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(sport['image'] as String,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: Colors.grey[400])),
                        Container(color: Colors.black.withOpacity(0.35)),
                        Center(
                          child: Text(
                            sport['label'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 28,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // ── Section blanche ───────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Boutons Créer / Rejoindre
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.group_add, size: 18),
                          label: const Text('Créer un Tournois'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.login, size: 18),
                          label: const Text('Rejoindre'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFCC00),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Liste des tournois
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _tournois.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) =>
                      _buildTournoiCard(_tournois[index]),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTournoiCard(Map<String, dynamic> t) {
    final inscrits = t['inscrits'] as int;
    final total = t['total'] as int;
    final progress = inscrits / total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre + badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t['name'] as String,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black)),
                  Text(t['type'] as String,
                      style: TextStyle(
                          color: Colors.grey[500], fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(t['status'] as String,
                    style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Grille infos
          Row(
            children: [
              Expanded(child: _infoCell('DATE DÉBUT', t['dateDebut'] as String)),
              Expanded(child: _infoCell('LIEU', t['lieu'] as String)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _infoCell('FORMAT', t['format'] as String)),
              Expanded(child: _infoCell('FRAIS', t['frais'] as String)),
            ],
          ),
          const SizedBox(height: 14),

          // Barre de progression
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Text('$inscrits / $total équipes inscrites',
              style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          const SizedBox(height: 14),

          // Bouton inscription
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text("S'inscrire à ce tournois",
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCell(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: Colors.grey[400],
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
      ],
    );
  }
}