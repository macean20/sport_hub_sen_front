import 'package:dio/dio.dart';

import '../models/paiement_model.dart';
import 'api_helper.dart';

class PaiementService {
  final Dio _dio = ApiHelper.createDio();

  Future<List<PaiementModel>> getPaiementsGestionnaire(String token) async {
    try {
      final response = await _dio.get(
        '/api/paiements/gestionnaire/me',
        options: ApiHelper.authOptions(token),
      );
      return _parsePaiements(response.data);
    } on DioException catch (e) {
      if (_isEmptyResponse(e)) return [];
      throw ApiHelper.readError(e, 'Impossible de charger les paiements');
    }
  }

  Future<List<PaiementModel>> getPaiementsCoach(String token) async {
    try {
      final response = await _dio.get(
        '/api/paiements/coach/me',
        options: ApiHelper.authOptions(token),
      );
      return _parsePaiements(response.data);
    } on DioException catch (e) {
      if (_isEmptyResponse(e)) return [];
      throw ApiHelper.readError(e, 'Impossible de charger les paiements');
    }
  }

  Future<String> payer({
    required int reservationId,
    required String token,
    String methode = 'WAVE',
  }) async {
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'reservationId': reservationId, 'methode': methode},
        options: ApiHelper.authOptions(token),
      );
      final paymentUrl = response.data['paymentUrl']?.toString();
      if (paymentUrl == null || paymentUrl.isEmpty) {
        throw 'Impossible de générer le lien de paiement';
      }
      return paymentUrl;
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de créer le paiement');
    }
  }

  Future<void> validerPaiement({
    required String transactionId,
    required String token,
  }) async {
    try {
      await _dio.put(
        '/api/paiements/success/$transactionId',
        options: ApiHelper.authOptions(token),
      );
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de valider le paiement');
    }
  }

  Future<PaiementModel> initierPaiementEspeces({
    required int reservationId,
    required String token,
  }) async {
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'reservationId': reservationId, 'methode': 'ESPECE'},
        options: ApiHelper.authOptions(token),
      );
      return PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible d\'initier le paiement en espèces');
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
        options: ApiHelper.authOptions(token),
      );
      return PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible d\'initier le paiement en espèces');
    }
  }

  Future<void> validerEspeces({
    required String transactionId,
    required String token,
  }) async {
    try {
      await _dio.put(
        '/api/paiements/success/$transactionId',
        options: ApiHelper.authOptions(token),
      );
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de valider le paiement');
    }
  }

  Future<void> encaisser({
    required int reservationId,
    required String methode,
    required String token,
  }) async {
    late final PaiementModel paiement;
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'reservationId': reservationId, 'methode': methode},
        options: ApiHelper.authOptions(token),
      );
      paiement = PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de créer le paiement');
    }

    if (paiement.transactionId.isEmpty) {
      throw 'Aucun identifiant de transaction reçu';
    }

    try {
      await _dio.put(
        '/api/paiements/success/${paiement.transactionId}',
        options: ApiHelper.authOptions(token),
      );
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Paiement créé mais validation échouée');
    }
  }

  Future<String> payerSeanceCoach({
    required int seanceCoachId,
    required String token,
    String methode = 'WAVE',
  }) async {
    try {
      final response = await _dio.post(
        '/api/paiements',
        data: {'seanceCoachId': seanceCoachId, 'methode': methode},
        options: ApiHelper.authOptions(token),
      );
      final paymentUrl = response.data['paymentUrl']?.toString();
      if (paymentUrl == null || paymentUrl.isEmpty) {
        throw 'Impossible de générer le lien de paiement';
      }
      return paymentUrl;
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de créer le paiement');
    }
  }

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
        options: ApiHelper.authOptions(token),
      );
      paiement = PaiementModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de créer le paiement');
    }

    if (paiement.transactionId.isEmpty) {
      throw 'Aucun identifiant de transaction reçu';
    }

    try {
      await _dio.put(
        '/api/paiements/success/${paiement.transactionId}',
        options: ApiHelper.authOptions(token),
      );
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Paiement créé mais validation échouée');
    }
  }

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
}
