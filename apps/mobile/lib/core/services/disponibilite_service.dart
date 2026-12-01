import 'package:dio/dio.dart';
import '../models/disponibilite_model.dart';
import 'api_helper.dart';

class DisponibiliteService {
  final Dio _dio = ApiHelper.createDio();

  Future<List<DisponibiliteModel>> getDisponibilitesTerrain({
    required int terrainId,
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/api/disponibilites/terrain/$terrainId',
        options: ApiHelper.authOptions(token),
      );
      return (response.data as List)
          .map((json) => DisponibiliteModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de charger les disponibilites');
    }
  }

  Future<List<DisponibiliteModel>> getDisponibilitesGestionnaireTerrain({
    required int terrainId,
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/api/gestionnaire/terrains/$terrainId/disponibilites',
        options: ApiHelper.authOptions(token),
      );
      return (response.data as List)
          .map((json) => DisponibiliteModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de charger les disponibilites');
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
        options: ApiHelper.authOptions(token),
      );
      return DisponibiliteModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible d ajouter la disponibilite');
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
        options: ApiHelper.authOptions(token),
      );
      return DisponibiliteModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible d ajouter la disponibilite');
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
        options: ApiHelper.authOptions(token),
      );
      return DisponibiliteModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Service statut disponibilite indisponible');
    }
  }
}
