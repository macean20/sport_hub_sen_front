import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sporthub_mobile/shared/widgets/seance_bottom_sheet.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/services/coach_service.dart';
import '../../../../../core/models/coach_model.dart';

class CoachTab extends ConsumerStatefulWidget {
  const CoachTab({super.key});

  @override
  ConsumerState<CoachTab> createState() => _CoachTabState();
}

class _CoachTabState extends ConsumerState<CoachTab> {
  final _coachService = CoachService();

  final List<CoachModel> _coachs = [];
  int _currentPage = 0;
  bool _isLastPage = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _chargerCoachs();
  }

  Future<void> _chargerCoachs({bool reset = false}) async {
    if (reset) {
      setState(() {
        _coachs.clear();
        _currentPage = 0;
        _isLastPage = false;
        _errorMessage = null;
      });
    }

    final token = ref.read(authProvider)?.token ?? '';

    setState(() {
      _isLoading = _coachs.isEmpty;
      _isLoadingMore = _coachs.isNotEmpty;
    });

    try {
      final result = await _coachService.getCoachsPage(
        token,
        page: _currentPage,
        size: 5,
      );

      final nouveaux = (result['content'] as List)
          .map((json) => CoachModel.fromJson(json))
          .toList();

      setState(() {
        _coachs.addAll(nouveaux);
        _isLastPage = result['last'] as bool;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _chargerPlus() async {
    if (_isLoadingMore || _isLastPage) return;
    _currentPage++;
    await _chargerCoachs();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null && _coachs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 48),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: const TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _chargerCoachs(reset: true),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_coachs.isEmpty) {
      return const Center(
        child: Text(
          'Aucun coach disponible',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _coachs.length + 1,
      itemBuilder: (context, index) {
        if (index == _coachs.length) {
          return _buildChargerPlusButton();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildCoachCard(_coachs[index]),
        );
      },
    );
  }

  Widget _buildChargerPlusButton() {
    if (_isLastPage && !_isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'Tous les coachs sont affichés',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          ),
        ),
      );
    }

    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
      child: OutlinedButton(
        onPressed: _chargerPlus,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          minimumSize: const Size(double.infinity, 0),
        ),
        child: const Text(
          'Charger plus',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildCoachCard(CoachModel coach) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary.withOpacity(0.15),
            backgroundImage:
                coach.imageUrl != null && coach.imageUrl!.isNotEmpty
                ? NetworkImage(coach.imageUrl!)
                : null,
            child: coach.imageUrl == null || coach.imageUrl!.isEmpty
                ? Text(
                    coach.prenom.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${coach.prenom} ${coach.nom}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  coach.description,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${coach.noteMoyenne}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${coach.tarif.toInt()} FCFA/h',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 90,
            child: ElevatedButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: SeanceBottomSheet(coach: coach),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Réserver',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
