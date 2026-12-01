import 'package:dio/dio.dart';
import '../models/coach_model.dart';
import '../../constants/api_constants.dart';
import '../models/disponibilite_coach_model.dart';

class CoachService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<Map<String, dynamic>> getCoachsPage(
    String token, {
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/coachs',
        queryParameters: {'page': page, 'size': size},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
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
      if (e.response?.statusCode == 401)
        throw 'Session expirée, reconnecte-toi';
      throw 'Impossible de charger les coachs';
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
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic> && data['message'] != null) {
        final message = data['message'].toString().replaceAll(
          "Une erreur est survenue : ",
          "",
        );
        throw message;
      }
      if (e.response?.statusCode == 401)
        throw 'Session expirée, reconnecte-toi';
      throw 'Impossible de réserver la séance';
    }
  }

  // CLIENT — liste les séances du client connecté
  Future<List<SeanceModel>> getMesSeances(String token) async {
    try {
      final response = await _dio.get(
        '/api/seances/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data;
      final list = data is List ? data : (data['content'] as List? ?? []);
      return list.map((json) => SeanceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401)
        throw 'Session expirée, reconnecte-toi';
      throw 'Impossible de charger les séances';
    }
  }

  // COACH — liste les séances du coach connecté
  Future<List<SeanceModel>> getMesSeancesCoach(String token) async {
    try {
      final response = await _dio.get(
        '/api/seances/coach/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data;
      final list = data is List ? data : (data['content'] as List? ?? []);
      return list.map((json) => SeanceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401)
        throw 'Session expirée, reconnecte-toi';
      throw 'Impossible de charger les séances';
    }
  }

  Future<List<DisponibiliteCoachModel>> getDisponibilitesCoach(
    int coachId,
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/disponibilites/coach/$coachId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return (response.data as List)
          .map((json) => DisponibiliteCoachModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401)
        throw 'Session expirée, reconnecte-toi';
      throw 'Impossible de charger les disponibilités';
    }
  }
}
