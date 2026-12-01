import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';
import '../models/paiement_model.dart';

class PaiementService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // ─── Paiements gestionnaire ───────────────────────────────────────────────

  Future<List<PaiementModel>> getPaiementsGestionnaire(String token) async {
    try {
      final response = await _dio.get(
        '/api/paiements/gestionnaire/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return _parsePaiements(response.data);
    } on DioException catch (e) {
      if (_isEmptyResponse(e)) return [];
      throw _readError(e, 'Impossible de charger les paiements');
    }
  }

  Future<List<PaiementModel>> getPaiementsCoach(String token) async {
    try {
      final response = await _dio.get(
        '/api/paiements/coach/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return _parsePaiements(response.data);
    } on DioException catch (e) {
      if (_isEmptyResponse(e)) return [];
      throw _readError(e, 'Impossible de charger les paiements');
    }
  }

  // ─── Paiement client (Wave / Orange Money) ────────────────────────────────
  // POST /api/paiements → retourne une URL PayDunya
  // Le client est redirigé vers cette URL pour payer

  Future<String> payer({
    required int reservationId,
    required String token,
    String methode = 'WAVE',
  }) async {
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'reservationId': reservationId, 'methode': methode},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final paymentUrl = response.data['paymentUrl']?.toString();
      if (paymentUrl == null || paymentUrl.isEmpty) {
        throw 'Impossible de générer le lien de paiement';
      }
      return paymentUrl;
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de créer le paiement');
    }
  }

  // ─── Validation paiement (mock) ───────────────────────────────────────────
  // PUT /api/paiements/success/{transactionId}

  Future<void> validerPaiement({
    required String transactionId,
    required String token,
  }) async {
    try {
      await _dio.put(
        '/api/paiements/success/$transactionId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de valider le paiement');
    }
  }

  // ─── ESPÈCES ÉTAPE 1 : client initie ─────────────────────────────────────
  // POST /api/paiements avec methode ESPECE — ne valide PAS
  // Retourne le PaiementModel avec transactionId pour que le coach puisse encaisser

  Future<PaiementModel> initierPaiementEspeces({
    required int reservationId,
    required String token,
  }) async {
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'reservationId': reservationId, 'methode': 'ESPECE'},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible d\'initier le paiement en espèces');
    }
  }

  Future<PaiementModel> initierPaiementEspecesCoach({
    required int seanceCoachId,
    required String token,
  }) async {
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'seanceCoachId': seanceCoachId, 'methode': 'ESPECE'},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible d\'initier le paiement en espèces');
    }
  }

  // ─── ESPÈCES ÉTAPE 2 : coach/gestionnaire valide ─────────────────────────
  // PUT /api/paiements/success/{transactionId}

  Future<void> validerEspeces({
    required String transactionId,
    required String token,
  }) async {
    try {
      await _dio.put(
        '/api/paiements/success/$transactionId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de valider le paiement');
    }
  }

  // ─── Encaissement gestionnaire ────────────────────────────────────────────
  // Chaîne deux appels :
  //   1. POST /api/paiements → crée le paiement, récupère transactionId
  //   2. PUT /api/paiements/success/{transactionId} → marque SUCCES
  //
  // À remplacer par PUT /api/paiements/encaisser/{reservationId}
  // dès que le backend ajoute l'endpoint dédié.

  Future<void> encaisser({
    required int reservationId,
    required String methode, // 'ESPECES', 'WAVE', 'ORANGE_MONEY'
    required String token,
  }) async {
    // Étape 1 : créer le paiement
    late final PaiementModel paiement;
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'reservationId': reservationId, 'methode': methode},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      paiement = PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de créer le paiement');
    }

    // Étape 2 : valider immédiatement avec le transactionId
    if (paiement.transactionId.isEmpty) {
      throw 'Aucun identifiant de transaction reçu';
    }

    try {
      await _dio.put(
        '/api/paiements/success/${paiement.transactionId}',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _readError(e, 'Paiement créé mais validation échouée');
    }
  }

  // Paiement séance coach par le client (Wave / Orange Money)
  // POST /api/paiements → { seanceCoachId, methode }
  Future<String> payerSeanceCoach({
    required int seanceCoachId,
    required String token,
    String methode = 'WAVE',
  }) async {
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'seanceCoachId': seanceCoachId, 'methode': methode},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final paymentUrl = response.data['paymentUrl']?.toString();
      if (paymentUrl == null || paymentUrl.isEmpty) {
        throw 'Impossible de générer le lien de paiement';
      }
      return paymentUrl;
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de créer le paiement');
    }
  }

  // Encaissement séance coach par le coach (espèces)
  // Chaîne POST /api/paiements + PUT /api/paiements/success/{transactionId}
  Future<void> encaisserSeanceCoach({
    required int seanceCoachId,
    required String token,
    String methode = 'ESPECES',
  }) async {
    late final PaiementModel paiement;
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'seanceCoachId': seanceCoachId, 'methode': methode},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      paiement = PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de créer le paiement');
    }

    if (paiement.transactionId.isEmpty) {
      throw 'Aucun identifiant de transaction reçu';
    }

    try {
      await _dio.put(
        '/api/paiements/success/${paiement.transactionId}',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _readError(e, 'Paiement créé mais validation échouée');
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  List<PaiementModel> _parsePaiements(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return data.map((json) => PaiementModel.fromJson(json)).toList();
    }
    if (data is Map<String, dynamic> && data['content'] is List) {
      return (data['content'] as List)
          .map((json) => PaiementModel.fromJson(json))
          .toList();
    }
    return [];
  }

  bool _isEmptyResponse(DioException e) {
    final status = e.response?.statusCode;
    return status == 204 || status == 404;
  }

  String _readError(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString().replaceAll(
        'Une erreur est survenue : ',
        '',
      );
    }
    if (e.response?.statusCode == 401) return 'Session expirée, reconnecte-toi';
    if (e.response?.statusCode == 403) return 'Accès réservé';
    return fallback;
  }
}
