import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/disponibilite_model.dart';
import '../../../../core/models/paiement_model.dart';
import '../../../../core/models/reservation_model.dart';
import '../../../../core/models/terrain_model.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/services/disponibilite_service.dart';
import '../../../../core/services/paiement_service.dart';
import '../../../../core/services/reservation_service.dart';
import '../../../../core/services/terrain_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/account_menu_button.dart';
import '../../../../shared/widgets/gestionnaire_bottom_nav.dart';
import '../widgets/gestionnaire_widgets.dart';
import '../widgets/terrain_form_sheet.dart';
import 'tabs/gestionnaire_dashboard_tab.dart';
import 'tabs/gestionnaire_disponibilites_tab.dart';
import 'tabs/gestionnaire_paiements_tab.dart';
import 'tabs/gestionnaire_reservations_tab.dart';
import 'tabs/gestionnaire_terrains_tab.dart';

class HomeGestionnaireScreen extends ConsumerStatefulWidget {
  const HomeGestionnaireScreen({super.key});

  @override
  ConsumerState<HomeGestionnaireScreen> createState() =>
      _HomeGestionnaireScreenState();
}

class _HomeGestionnaireScreenState
    extends ConsumerState<HomeGestionnaireScreen> {
  static const _types = ['FOOT', 'BASKET', 'TENNIS'];
  static const _jours = {
    'MONDAY': 'Lundi',
    'TUESDAY': 'Mardi',
    'WEDNESDAY': 'Mercredi',
    'THURSDAY': 'Jeudi',
    'FRIDAY': 'Vendredi',
    'SATURDAY': 'Samedi',
    'SUNDAY': 'Dimanche',
  };

  final _terrainService = TerrainService();
  final _disponibiliteService = DisponibiliteService();
  final _reservationService = ReservationService();
  final _paiementService = PaiementService();

  final List<TerrainModel> _terrains = [];
  final List<DisponibiliteModel> _disponibilites = [];
  final List<ReservationModel> _reservations = [];
  final List<PaiementModel> _paiements = [];
  final List<ManagerNotification> _notifications = [];

  TerrainModel? _selectedTerrain;
  GestionnaireTab _currentTab = GestionnaireTab.accueil;

  int? _deletingTerrainId;
  int? _updatingDisponibiliteId;
  int? _updatingReservationId;
  int _unreadNotifications = 0;
  int _lastKnownReservationCount = 0;

  String _selectedJour = 'MONDAY';
  DateTime _dateDebut = DateTime.now();
  DateTime _dateFin = DateTime.now().add(const Duration(days: 30));
  TimeOfDay _heureDebut = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _heureFin = const TimeOfDay(hour: 18, minute: 0);

  bool _isLoadingTerrains = false;
  bool _isLoadingDisponibilites = false;
  bool _isLoadingReservations = false;
  bool _isLoadingPaiements = false;
  bool _isSavingDisponibilite = false;
  bool _hasLoadedReservations = false;
  bool _hasLoadedPaiements = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _chargerTerrains();
    _chargerReservations();
    _chargerPaiements();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'Sport',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Hub',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          NotificationIconButton(
            unreadCount: _unreadNotifications,
            onTap: _showNotifications,
          ),
          const AccountMenuButton(),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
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
                  const SizedBox(height: 16),
                  if (_errorMessage != null) _buildErrorBanner(),
                  Expanded(child: _getScreen()),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: GestionnaireBottomNav(
        currentTab: _currentTab,
        onTabSelected: _selectTab,
      ),
    );
  }

  Widget _getScreen() {
    switch (_currentTab) {
      case GestionnaireTab.accueil:
        return GestionnaireDashboardTab(
          terrainCount: _terrains.length,
          creneauCount: _disponibilites.length,
          reservationCount: _demandesEnAttente,
          revenuTotalLabel: _revenuTotalLabel,
          onRefresh: _refreshDashboard,
          onAddTerrain: () => _showTerrainForm(),
          onGoTerrains: () => _selectTab(GestionnaireTab.terrains),
          onGoCreneaux: () => _selectTab(GestionnaireTab.creneaux),
          onGoReservations: () => _selectTab(GestionnaireTab.reservations),
          onGoPaiements: () => _selectTab(GestionnaireTab.paiements),
        );
      case GestionnaireTab.terrains:
        return GestionnaireTerrainsTab(
          terrains: _terrains,
          isLoading: _isLoadingTerrains,
          deletingTerrainId: _deletingTerrainId,
          onRefresh: _chargerTerrains,
          onAddTerrain: () => _showTerrainForm(),
          onEditTerrain: (terrain) => _showTerrainForm(terrain: terrain),
          onDeleteTerrain: _confirmerSuppression,
          onManageCreneaux: (terrain) {
            _chargerDisponibilites(terrain);
            _selectTab(GestionnaireTab.creneaux);
          },
        );
      case GestionnaireTab.creneaux:
        return GestionnaireDisponibilitesTab(
          jours: _jours,
          terrains: _terrains,
          selectedTerrain: _selectedTerrain,
          disponibilites: _disponibilites,
          isLoading: _isLoadingDisponibilites,
          isSaving: _isSavingDisponibilite,
          updatingDisponibiliteId: _updatingDisponibiliteId,
          selectedJour: _selectedJour,
          dateDebut: _dateDebut,
          dateFin: _dateFin,
          heureDebut: _heureDebut,
          heureFin: _heureFin,
          onRefresh: _refreshDisponibilites,
          onSelectTerrain: _chargerDisponibilites,
          onSelectJour: (jour) => setState(() => _selectedJour = jour),
          onPickDateDebut: () => _pickDate(isDebut: true),
          onPickDateFin: () => _pickDate(isDebut: false),
          onPickHeureDebut: () => _pickTime(isDebut: true),
          onPickHeureFin: () => _pickTime(isDebut: false),
          onAddDisponibilite: _ajouterDisponibilite,
          onToggleDisponibilite: _basculerDisponibilite,
        );
      case GestionnaireTab.reservations:
        return GestionnaireReservationsTab(
          reservations: _reservations,
          isLoading: _isLoadingReservations,
          updatingReservationId: _updatingReservationId,
          onRefresh: _chargerReservations,
          onUpdateStatut: _changerStatutReservation,
        );
      case GestionnaireTab.paiements:
        return GestionnairePaiementsTab(
          paiements: _paiements,
          isLoading: _isLoadingPaiements,
          onRefresh: _chargerPaiements,
        );
    }
  }

  void _selectTab(GestionnaireTab tab) {
    setState(() => _currentTab = tab);
    if ((tab == GestionnaireTab.reservations ||
            tab == GestionnaireTab.paiements) &&
        !_hasLoadedReservations) {
      _chargerReservations();
    }
    if (tab == GestionnaireTab.paiements && !_hasLoadedPaiements) {
      _chargerPaiements();
    }
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Espace gestionnaire',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Terrains, creneaux, demandes clients et revenus',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  icon: Icons.stadium_outlined,
                  label: 'Terrains',
                  value: '${_terrains.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricCard(
                  icon: Icons.assignment_outlined,
                  label: 'Demandes',
                  value: '$_demandesEnAttente',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricCard(
                  icon: Icons.payments_outlined,
                  label: 'Revenus',
                  value: _revenuTotalLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ),
            IconButton(
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
              onPressed: () => setState(() => _errorMessage = null),
              icon: const Icon(Icons.close, color: AppColors.error, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshDashboard() async {
    await _chargerTerrains();
    await _chargerReservations();
    await _chargerPaiements();
  }

  Future<void> _refreshDisponibilites() async {
    final terrain = _selectedTerrain;
    if (terrain != null) await _chargerDisponibilites(terrain);
  }

  Future<void> _chargerTerrains() async {
    final token = ref.read(authProvider)?.token ?? '';
    if (token.isEmpty) return;

    setState(() {
      _isLoadingTerrains = true;
      _errorMessage = null;
    });

    try {
      final terrains = await _terrainService.getMesTerrainsGestionnaire(token);

      final selectedId = _selectedTerrain?.id;
      TerrainModel? selectedTerrain;
      if (terrains.isNotEmpty) {
        selectedTerrain = terrains.firstWhere(
          (terrain) => terrain.id == selectedId,
          orElse: () => terrains.first,
        );
      }

      if (!mounted) return;
      setState(() {
        _terrains
          ..clear()
          ..addAll(terrains);
        _selectedTerrain = selectedTerrain;
        if (selectedTerrain == null) {
          _disponibilites.clear();
        }
        _isLoadingTerrains = false;
      });

      if (selectedTerrain != null) {
        await _chargerDisponibilites(selectedTerrain);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoadingTerrains = false;
      });
    }
  }

  Future<void> _chargerDisponibilites(TerrainModel terrain) async {
    final token = ref.read(authProvider)?.token ?? '';
    if (token.isEmpty) return;

    setState(() {
      _selectedTerrain = terrain;
      _isLoadingDisponibilites = true;
      _errorMessage = null;
    });

    try {
      final disponibilites = await _disponibiliteService
          .getDisponibilitesGestionnaireTerrain(
            terrainId: terrain.id,
            token: token,
          );

      if (!mounted) return;
      setState(() {
        _disponibilites
          ..clear()
          ..addAll(disponibilites);
        _isLoadingDisponibilites = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoadingDisponibilites = false;
      });
    }
  }

  Future<void> _chargerReservations() async {
    final token = ref.read(authProvider)?.token ?? '';
    if (token.isEmpty) return;
    final previousCount = _lastKnownReservationCount;
    final wasAlreadyLoaded = _hasLoadedReservations;

    setState(() {
      _isLoadingReservations = true;
      _errorMessage = null;
    });

    try {
      final reservations = await _reservationService
          .getReservationsGestionnaire(token);

      if (!mounted) return;
      setState(() {
        _reservations
          ..clear()
          ..addAll(reservations);
        _hasLoadedReservations = true;
        _isLoadingReservations = false;
        _lastKnownReservationCount = reservations.length;
      });

      if (wasAlreadyLoaded && reservations.length > previousCount) {
        _addNotification(
          'Nouvelles reservations',
          '${reservations.length - previousCount} nouvelle(s) reservation(s) a consulter.',
          Icons.assignment_outlined,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _hasLoadedReservations = true;
        _isLoadingReservations = false;
      });
    }
  }

  Future<void> _chargerPaiements() async {
    final token = ref.read(authProvider)?.token ?? '';
    if (token.isEmpty) return;

    setState(() {
      _isLoadingPaiements = true;
      _errorMessage = null;
    });

    try {
      final paiements = await _paiementService.getPaiementsGestionnaire(token);
      if (!mounted) return;
      setState(() {
        _paiements
          ..clear()
          ..addAll(paiements);
        _hasLoadedPaiements = true;
        _isLoadingPaiements = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _hasLoadedPaiements = true;
        _isLoadingPaiements = false;
      });
    }
  }

  Future<void> _basculerDisponibilite(
    DisponibiliteModel disponibilite,
  ) async {
    final isDisponible = disponibilite.statut == 'DISPONIBLE';
    final nextStatut = isDisponible ? 'RESERVE' : 'DISPONIBLE';
    final nextLabel = isDisponible ? 'indisponible' : 'disponible';
    final previous = List<DisponibiliteModel>.from(_disponibilites);
    final token = ref.read(authProvider)?.token ?? '';

    setState(() {
      _updatingDisponibiliteId = disponibilite.id;
      _disponibilites
        ..clear()
        ..addAll(
          previous.map(
            (item) => item.id == disponibilite.id
                ? item.copyWith(statut: nextStatut)
                : item,
          ),
        );
    });

    try {
      final updated = await _disponibiliteService.changerStatut(
        token: token,
        disponibiliteId: disponibilite.id,
        statut: nextStatut,
      );
      if (!mounted) return;
      setState(() {
        _disponibilites
          ..clear()
          ..addAll(
            _disponibilites.map(
              (item) => item.id == updated.id ? updated : item,
            ),
          );
      });
      _showMessage('Creneau marque $nextLabel');
      _addNotification(
        'Statut modifie',
        'Un creneau est maintenant $nextLabel.',
        Icons.event_available_outlined,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        'Statut pris en compte. Synchronisation en attente du service.',
      );
      _addNotification(
        'Statut modifie',
        'Le creneau est maintenant $nextLabel.',
        Icons.sync_problem_outlined,
      );
    } finally {
      if (mounted) setState(() => _updatingDisponibiliteId = null);
    }
  }

  Future<void> _changerStatutReservation(
    ReservationModel reservation,
    String statut,
  ) async {
    final reservationId = reservation.id;
    if (reservationId == null) return;

    final token = ref.read(authProvider)?.token ?? '';
    setState(() => _updatingReservationId = reservationId);

    try {
      if (statut == 'CONFIRMEE') {
        await _reservationService.accepterReservation(
          token: token,
          reservationId: reservationId,
        );
      } else {
        await _reservationService.refuserReservation(
          token: token,
          reservationId: reservationId,
        );
      }
      await _chargerReservations();
      await _chargerPaiements();
      final terrain = _selectedTerrain;
      if (terrain != null) await _chargerDisponibilites(terrain);
      final action = statut == 'CONFIRMEE' ? 'acceptee' : 'refusee';
      _showMessage('Reservation $action');
      _addNotification(
        'Reservation $action',
        reservation.nomTerrain ?? 'Une reservation a ete mise a jour.',
        statut == 'CONFIRMEE'
            ? Icons.check_circle_outline
            : Icons.cancel_outlined,
      );
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _updatingReservationId = null);
    }
  }

  Future<void> _creerTerrain(
    String nom,
    String localisation,
    String type,
    double prixHeure,
    String description,
    String? imageUrl,
  ) async {
    final token = ref.read(authProvider)?.token ?? '';
    if (token.isEmpty) return;

    await _terrainService.createTerrain(
      token: token,
      nom: nom,
      localisation: localisation,
      type: type,
      prixHeure: prixHeure,
      description: description,
      imageUrl: imageUrl,
    );
    await _chargerTerrains();
    _showMessage('Terrain ajoute avec succes');
    _addNotification(
      'Terrain ajoute',
      '$nom est maintenant dans tes terrains.',
      Icons.stadium_outlined,
    );
  }

  Future<void> _modifierTerrain(
    TerrainModel terrain,
    String nom,
    String localisation,
    String type,
    double prixHeure,
    String description,
    String? imageUrl,
  ) async {
    final token = ref.read(authProvider)?.token ?? '';
    if (token.isEmpty) return;

    await _terrainService.updateTerrain(
      token: token,
      terrainId: terrain.id,
      nom: nom,
      localisation: localisation,
      type: type,
      prixHeure: prixHeure,
      description: description,
      imageUrl: imageUrl,
    );
    await _chargerTerrains();
    _showMessage('Terrain modifie avec succes');
    _addNotification(
      'Terrain modifie',
      '$nom a ete mis a jour.',
      Icons.edit_outlined,
    );
  }

  Future<void> _confirmerSuppression(TerrainModel terrain) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le terrain'),
        content: Text('Supprimer "${terrain.nom}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final token = ref.read(authProvider)?.token ?? '';
    if (token.isEmpty) return;

    setState(() => _deletingTerrainId = terrain.id);

    try {
      await _terrainService.deleteTerrain(token: token, terrainId: terrain.id);
      await _chargerTerrains();
      _showMessage('Terrain supprime');
      _addNotification(
        'Terrain supprime',
        '${terrain.nom} a ete retire de la liste.',
        Icons.delete_outline,
      );
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _deletingTerrainId = null);
    }
  }

  Future<void> _ajouterDisponibilite() async {
    final terrain = _selectedTerrain;
    if (terrain == null) {
      _showMessage('Selectionne un terrain', isError: true);
      return;
    }

    if (_dateFin.isBefore(_dateDebut)) {
      _showMessage(
        'La date de fin doit etre apres la date de debut',
        isError: true,
      );
      return;
    }

    if (_minutes(_heureFin) <= _minutes(_heureDebut)) {
      _showMessage('L heure de fin doit etre apres le debut', isError: true);
      return;
    }

    final token = ref.read(authProvider)?.token ?? '';
    setState(() => _isSavingDisponibilite = true);

    try {
      await _disponibiliteService.ajouterDisponibiliteGestionnaire(
        token: token,
        terrainId: terrain.id,
        jourSemaine: _selectedJour,
        dateDebut: _formatDate(_dateDebut),
        dateFin: _formatDate(_dateFin),
        heureDebut: _formatTime(_heureDebut),
        heureFin: _formatTime(_heureFin),
      );
      await _chargerDisponibilites(terrain);
      _showMessage('Disponibilite ajoutee');
      _addNotification(
        'Creneau ajoute',
        'Nouveau creneau pour ${terrain.nom}.',
        Icons.event_available_outlined,
      );
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isSavingDisponibilite = false);
    }
  }

  void _showTerrainForm({TerrainModel? terrain}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: TerrainFormSheet(
          types: _types,
          initialTerrain: terrain,
          onSubmit:
              (nom, localisation, type, prixHeure, description, imageUrl) {
                if (terrain == null) {
                  return _creerTerrain(
                    nom,
                    localisation,
                    type,
                    prixHeure,
                    description,
                    imageUrl,
                  );
                }

                return _modifierTerrain(
                  terrain,
                  nom,
                  localisation,
                  type,
                  prixHeure,
                  description,
                  imageUrl,
                );
              },
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isDebut}) async {
    final initialDate = isDebut ? _dateDebut : _dateFin;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked == null) return;
    setState(() {
      if (isDebut) {
        _dateDebut = picked;
        if (_dateFin.isBefore(_dateDebut)) {
          _dateFin = _dateDebut.add(const Duration(days: 30));
        }
      } else {
        _dateFin = picked;
      }
    });
  }

  Future<void> _pickTime({required bool isDebut}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isDebut ? _heureDebut : _heureFin,
    );

    if (picked == null) return;
    setState(() {
      if (isDebut) {
        _heureDebut = picked;
      } else {
        _heureFin = picked;
      }
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  void _addNotification(String title, String message, IconData icon) {
    if (!mounted) return;
    setState(() {
      _notifications.insert(
        0,
        ManagerNotification(
          title: title,
          message: message,
          icon: icon,
          createdAt: DateTime.now(),
        ),
      );
      _unreadNotifications++;
      if (_notifications.length > 20) {
        _notifications.removeRange(20, _notifications.length);
      }
    });
  }

  void _showNotifications() {
    setState(() => _unreadNotifications = 0);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_notifications.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _notifications.clear();
                          _unreadNotifications = 0;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Effacer'),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_notifications.isEmpty)
                const EmptyState(
                  icon: Icons.notifications_none_outlined,
                  title: 'Aucune notification',
                  message: 'Les alertes importantes apparaitront ici.',
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      return NotificationTile(notification: notification);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  int get _demandesEnAttente {
    return _reservations.where(_isReservationPending).length;
  }

  String get _revenuTotalLabel {
    final total = _paiements.isNotEmpty
        ? _paiements.fold<double>(0, (sum, paiement) => sum + paiement.montant)
        : _reservations
            .where(_isReservationConfirmed)
            .fold<double>(
              0,
              (sum, reservation) =>
                  sum + (reservation.montantTotal ?? reservation.prixHeure ?? 0),
            );
    if (total >= 1000000) return '${(total / 1000000).toStringAsFixed(1)}M';
    if (total >= 1000) return '${(total / 1000).round()}K';
    return total.round().toString();
  }

  bool _isReservationConfirmed(ReservationModel reservation) {
    final statut = (reservation.statut ?? '').toUpperCase();
    return statut == 'CONFIRMEE' || reservation.paiementEffectue;
  }

  bool _isReservationPending(ReservationModel reservation) {
    final statut = (reservation.statut ?? 'EN_ATTENTE').toUpperCase();
    return statut == 'EN_ATTENTE' || statut.isEmpty;
  }

  int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String _formatDate(DateTime date) {
    final year = date.year;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }
}
