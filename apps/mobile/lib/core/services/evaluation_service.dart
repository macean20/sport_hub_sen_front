import 'package:dio/dio.dart';
import '../../constants/api_constants.dart';

class EvaluationService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  Future<void> evaluerTerrain({
    required int reservationId,
    required int note,
    required String token,
    String? commentaire,
    List<String> criteres = const [
      'PROPRETE',
      'EQUIPEMENT',
      'RAPPORT_QUALITE_PRIX',
    ],
  }) async {
    try {
      await _dio.post(
        '/api/evaluations',
        data: {
          'note': note,
          'commentaire': commentaire ?? '',
          'criteres': criteres,
          'reservationId': reservationId,
          'seanceCoachId': null,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _readError(e, 'Impossible d\'envoyer l\'évaluation');
    }
  }

  Future<void> evaluerCoach({
    required int seanceCoachId,
    required int note,
    required String token,
    String? commentaire,
    List<String> criteres = const [
      'PROFESSIONNALISME',
      'PONCTUALITE',
      'COMMUNICATION',
    ],
  }) async {
    try {
      await _dio.post(
        '/api/evaluations',
        data: {
          'note': note,
          'commentaire': commentaire ?? '',
          'criteres': criteres,
          'reservationId': null,
          'seanceCoachId': seanceCoachId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _readError(e, 'Impossible d\'envoyer l\'évaluation');
    }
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
    // 409 = évaluation déjà soumise
    if (e.response?.statusCode == 409)
      return 'Vous avez déjà évalué cette réservation';
    return fallback;
  }
}
