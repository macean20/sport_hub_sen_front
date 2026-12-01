import 'package:dio/dio.dart';
import 'api_helper.dart';

class EvaluationService {
  final Dio _dio = ApiHelper.createDio();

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
        options: ApiHelper.authOptions(token),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw 'Vous avez déjà évalué cette réservation';
      }
      throw ApiHelper.readError(e, 'Impossible d\'envoyer l\'évaluation');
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
        options: ApiHelper.authOptions(token),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw 'Vous avez déjà évalué ce coach';
      }
      throw ApiHelper.readError(e, 'Impossible d\'envoyer l\'évaluation');
    }
  }
}
