import 'package:dio/dio.dart';
import '../models/coach_model.dart';
import '../models/disponibilite_coach_model.dart';
import 'api_helper.dart';

class CoachService {
  final Dio _dio = ApiHelper.createDio();

  Future<Map<String, dynamic>> getCoachsPage(
    String token, {
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/coachs',
        queryParameters: {'page': page, 'size': size},
        options: ApiHelper.authOptions(token),
      );
      final data = response.data;
      if (data is List) {
        return {'content': data, 'last': true, 'totalElements': data.length};
      }
      return {
        'content': data['content'] ?? [],
        'last': data['last'] ?? true,
        'totalElements': data['totalElements'] ?? 0,
      };
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de charger les coachs');
    }
  }

  Future<List<CoachModel>> getCoachs(String token) async {
    final result = await getCoachsPage(token);
    return (result['content'] as List)
        .map((json) => CoachModel.fromJson(json))
        .toList();
  }

  Future<void> reserverSeance(SeanceModel seance, String token) async {
    try {
      await _dio.post(
        '/api/seances',
        data: seance.toJson(),
        options: ApiHelper.authOptions(token),
      );
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de réserver la séance');
    }
  }

  Future<List<SeanceModel>> getMesSeances(String token) async {
    try {
      final response = await _dio.get(
        '/api/seances/me',
        options: ApiHelper.authOptions(token),
      );
      final data = response.data;
      final list = data is List ? data : (data['content'] as List? ?? []);
      return list.map((json) => SeanceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de charger les séances');
    }
  }

  Future<List<SeanceModel>> getMesSeancesCoach(String token) async {
    try {
      final response = await _dio.get(
        '/api/seances/coach/me',
        options: ApiHelper.authOptions(token),
      );
      final data = response.data;
      final list = data is List ? data : (data['content'] as List? ?? []);
      return list.map((json) => SeanceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de charger les séances');
    }
  }

  Future<List<DisponibiliteCoachModel>> getDisponibilitesCoach(
    int coachId,
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/disponibilites/coach/$coachId',
        options: ApiHelper.authOptions(token),
      );
      return (response.data as List)
          .map((json) => DisponibiliteCoachModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de charger les disponibilités');
    }
  }
}
