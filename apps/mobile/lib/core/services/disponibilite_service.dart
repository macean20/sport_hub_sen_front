import 'package:dio/dio.dart';
import '../../constants/api_constants.dart';
import '../models/disponibilite_model.dart';

class DisponibiliteService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  Future<List<DisponibiliteModel>> getDisponibilitesTerrain({
    required int terrainId,
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/api/disponibilites/terrain/$terrainId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return (response.data as List)
          .map((json) => DisponibiliteModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de charger les disponibilites');
    }
  }

  Future<List<DisponibiliteModel>> getDisponibilitesGestionnaireTerrain({
    required int terrainId,
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/api/gestionnaire/terrains/$terrainId/disponibilites',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return (response.data as List)
          .map((json) => DisponibiliteModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de charger les disponibilites');
    }
  }

  Future<DisponibiliteModel> ajouterDisponibilite({
    required String token,
    required int terrainId,
    required String jourSemaine,
    required String dateDebut,
    required String dateFin,
    required String heureDebut,
    required String heureFin,
  }) async {
    try {
      final response = await _dio.post(
        '/api/disponibilites',
        data: {
          'terrainId': terrainId,
          'jourSemaine': jourSemaine,
          'dateDebut': dateDebut,
          'dateFin': dateFin,
          'heureDebut': heureDebut,
          'heureFin': heureFin,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return DisponibiliteModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible d ajouter la disponibilite');
    }
  }

  Future<DisponibiliteModel> ajouterDisponibiliteGestionnaire({
    required String token,
    required int terrainId,
    required String jourSemaine,
    required String dateDebut,
    required String dateFin,
    required String heureDebut,
    required String heureFin,
  }) async {
    try {
      final response = await _dio.post(
        '/api/gestionnaire/disponibilites',
        data: {
          'terrainId': terrainId,
          'jourSemaine': jourSemaine,
          'dateDebut': dateDebut,
          'dateFin': dateFin,
          'heureDebut': heureDebut,
          'heureFin': heureFin,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return DisponibiliteModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible d ajouter la disponibilite');
    }
  }

  Future<DisponibiliteModel> changerStatut({
    required String token,
    required int disponibiliteId,
    required String statut,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/disponibilites/$disponibiliteId/statut',
        queryParameters: {'statut': statut},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return DisponibiliteModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Service statut disponibilite indisponible');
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
    if (e.response?.statusCode == 401) {
      return 'Session expiree, reconnecte-toi';
    }
    return fallback;
  }
}
