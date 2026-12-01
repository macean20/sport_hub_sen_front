import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../../../../core/services/terrain_service.dart';
import '../../../../../core/models/terrain_model.dart';
import '../../../../../shared/widgets/reservation_bottom_sheet.dart';

class TerrainsTab extends ConsumerStatefulWidget {
  const TerrainsTab({super.key});

  @override
  ConsumerState<TerrainsTab> createState() => _TerrainsTabState();
}

class _TerrainsTabState extends ConsumerState<TerrainsTab> {
  final _terrainService = TerrainService();
  final _searchController = TextEditingController();

  int _selectedFilter = 0;
  String _searchQuery = '';
  final List<String> _filters = ['Tous', 'FOOT', 'BASKET', 'TENNIS'];

  // Pagination (utilisée uniquement pour le filtre "Tous")
  final List<TerrainModel> _terrains = [];
  int _currentPage = 0;
  bool _isLastPage = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  // Résultats filtrés côté serveur (non null quand un filtre type est actif)
  List<TerrainModel>? _filteredTerrains;
  bool _isFilterLoading = false;

  @override
  void initState() {
    super.initState();
    _chargerTerrains();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _chargerTerrains({bool reset = false}) async {
    if (reset) {
      setState(() {
        _terrains.clear();
        _currentPage = 0;
        _isLastPage = false;
        _errorMessage = null;
      });
    }

    final token = ref.read(authProvider)?.token ?? '';
    setState(() => _isLoading = _terrains.isEmpty);
    setState(() => _isLoadingMore = _terrains.isNotEmpty);

    try {
      final result = await _terrainService.getTerrainsPage(
        token,
        page: _currentPage,
        size: 10,
      );
      final nouveaux = (result['content'] as List)
          .map((json) => TerrainModel.fromJson(json))
          .toList();
      setState(() {
        _terrains.addAll(nouveaux);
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
    await _chargerTerrains();
  }

  Future<void> _appliquerFiltre(int index) async {
    if (_selectedFilter == index) return;
    setState(() {
      _selectedFilter = index;
      _searchController.clear();
      _searchQuery = '';
    });

    if (index == 0) {
      setState(() => _filteredTerrains = null);
      return;
    }

    final token = ref.read(authProvider)?.token ?? '';
    setState(() => _isFilterLoading = true);

    try {
      final result = await _terrainService.getTerrainsByType(
        _filters[index],
        token,
      );
      setState(() {
        _filteredTerrains = result;
        _isFilterLoading = false;
      });
    } catch (e) {
      setState(() {
        _filteredTerrains = [];
        _isFilterLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  List<TerrainModel> get _terrainsFiltres {
    var liste = _filteredTerrains ?? _terrains;

    if (_searchQuery.isNotEmpty) {
      liste = liste.where((t) {
        return t.nom.toLowerCase().contains(_searchQuery) ||
            t.localisation.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    return liste;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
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
                _buildSearchBar(),
                const SizedBox(height: 16),
                _buildFilters(),
                const SizedBox(height: 16),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () => _chargerTerrains(reset: true),
                    child: _buildContent(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: Colors.grey[500], size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.black87, fontSize: 15),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: 'Rechercher un terrain...',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
                  border: InputBorder.none,
                  isDense: true,
                  filled: true,
                  fillColor:
                      Colors.grey[100], // ← même couleur que le container
                ),
              ),
            ),
            if (_searchQuery.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                child: Icon(Icons.close, color: Colors.grey[500], size: 18),
              ),
          ],
        ),
      ),
    );
  }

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
            onTap: () => _appliquerFiltre(index),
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

  Widget _buildScrollable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(height: constraints.maxHeight, child: child),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading || _isFilterLoading) {
      return _buildScrollable(
        const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_errorMessage != null && _terrains.isEmpty) {
      return _buildScrollable(
        Center(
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
                onPressed: () => _chargerTerrains(reset: true),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    final filtres = _terrainsFiltres;

    if (filtres.isEmpty) {
      return _buildScrollable(
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, color: Colors.grey.shade400, size: 48),
              const SizedBox(height: 12),
              Text(
                _searchQuery.isNotEmpty
                    ? 'Aucun terrain pour "$_searchQuery"'
                    : 'Aucun terrain disponible',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filtres.length + 1,
      itemBuilder: (context, index) {
        if (index == filtres.length) return _buildChargerPlusButton();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildTerrainCard(filtres[index]),
        );
      },
    );
  }

  Widget _buildChargerPlusButton() {
    // Cache si filtre type actif ou recherche active
    if (_filteredTerrains != null || _searchQuery.isNotEmpty) {
      return const SizedBox.shrink();
    }

    if (_isLastPage && !_isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'Tous les terrains sont affichés',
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

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.grey[300],
      child: const Center(
        child: Icon(Icons.stadium_outlined, color: Colors.grey, size: 48),
      ),
    );
  }

  Widget _buildTerrainCard(TerrainModel terrain) {
    final imageUrl = terrain.imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 200,
        child: Stack(
          fit: StackFit.expand,
          children: [
            imageUrl != null
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
                  )
                : _buildImagePlaceholder(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A3A2A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      terrain.type,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    terrain.nom,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    terrain.localisation,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.start,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        terrain.noteMoyenne > 0
                            ? terrain.noteMoyenne.toStringAsFixed(1)
                            : 'Pas encore noté',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${terrain.prixHeure.toInt()} ',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const TextSpan(
                                text: 'FCFA/h',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 110,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => Padding(
                                  padding: EdgeInsets.only(
                                    bottom: MediaQuery.of(
                                      context,
                                    ).viewInsets.bottom,
                                  ),
                                  child: ReservationBottomSheet(
                                    terrain: terrain,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Réserver',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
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
    );
  }
}
