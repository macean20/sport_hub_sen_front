import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';
import '../models/terrain_model.dart';

class TerrainService {
  static final String _baseUrl = ApiConstants.baseUrl;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<Map<String, dynamic>> getTerrainsPage(
    String token, {
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/terrains',
        queryParameters: {'page': page, 'size': size},
        options: _authOptions(token),
      );

      final data = response.data;
      if (data is List) {
        return {'content': data, 'last': true, 'totalElements': data.length};
      }

      if (data is Map) {
        final content = data['content'];
        return {
          'content': content is List ? content : const [],
          'last': data['last'] ?? true,
          'totalElements': data['totalElements'] ?? 0,
        };
      }

      return {'content': const [], 'last': true, 'totalElements': 0};
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de charger les terrains');
    }
  }

  Future<List<TerrainModel>> getTerrains(String token) async {
    final result = await getTerrainsPage(token);
    final content = result['content'];
    if (content is! List) return const [];
    return content.map((json) => TerrainModel.fromJson(json)).toList();
  }

  Future<List<TerrainModel>> getTerrainsByType(
    String type,
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/terrains/type',
        queryParameters: {'type': type},
        options: _authOptions(token),
      );
      return _parseList(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de filtrer par type');
    }
  }

  Future<List<TerrainModel>> getTerrainsByLocalisation(
    String ville,
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/terrains/localisation',
        queryParameters: {'ville': ville},
        options: _authOptions(token),
      );
      return _parseList(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de filtrer par localisation');
    }
  }

  Future<List<TerrainModel>> getTerrainsByPrixMax(
    double prix,
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/terrains/prix',
        queryParameters: {'prix': prix},
        options: _authOptions(token),
      );
      return _parseList(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de filtrer par prix');
    }
  }

  List<TerrainModel> _parseList(dynamic data) {
    final list = data is List
        ? data
        : data is Map
        ? (data['content'] as List? ?? const [])
        : const [];
    return (list as List).map((json) => TerrainModel.fromJson(json)).toList();
  }

  Future<List<TerrainModel>> getMesTerrainsGestionnaire(String token) async {
    try {
      final response = await _dio.get(
        '/api/gestionnaire/terrains',
        options: _authOptions(token),
      );
      final data = response.data;
      final list = data is List
          ? data
          : data is Map<String, dynamic>
          ? data['content'] as List? ?? const []
          : const [];
      return list.map((json) => TerrainModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de charger tes terrains');
    }
  }

  Future<TerrainModel> createTerrain({
    required String token,
    required String nom,
    required String localisation,
    required String type,
    required double prixHeure,
    required String description,
    String? imageUrl,
  }) async {
    try {
      final response = await _dio.post(
        '/api/gestionnaire/terrains',
        data: {
          'nom': nom,
          'localisation': localisation,
          'type': type,
          'prixHeure': prixHeure,
          'description': description,
          'noteMoyenne': 0.0,
          if (imageUrl != null && imageUrl.trim().isNotEmpty)
            'imageUrl': imageUrl.trim(),
        },
        options: _authOptions(token),
      );

      return TerrainModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de creer le terrain');
    }
  }

  Future<TerrainModel> updateTerrain({
    required String token,
    required int terrainId,
    required String nom,
    required String localisation,
    required String type,
    required double prixHeure,
    required String description,
    String? imageUrl,
  }) async {
    try {
      final response = await _dio.put(
        '/api/gestionnaire/terrains/$terrainId',
        data: {
          'nom': nom,
          'localisation': localisation,
          'type': type,
          'prixHeure': prixHeure,
          'description': description,
          'noteMoyenne': 0.0,
          if (imageUrl != null && imageUrl.trim().isNotEmpty)
            'imageUrl': imageUrl.trim(),
        },
        options: _authOptions(token),
      );

      return TerrainModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de modifier le terrain');
    }
  }

  Future<void> deleteTerrain({
    required String token,
    required int terrainId,
  }) async {
    try {
      await _dio.delete(
        '/api/gestionnaire/terrains/$terrainId',
        options: _authOptions(token),
      );
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de supprimer le terrain');
    }
  }

  String _readError(DioException e, String fallback) {
    final statusCode = e.response?.statusCode;
    if (statusCode == 401 || statusCode == 403) {
      return 'Session expiree ou invalide. Deconnecte-toi puis reconnecte-toi.';
    }

    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString().replaceAll(
        'Une erreur est survenue : ',
        '',
      );
    }
    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }
    return fallback;
  }

  Options _authOptions(String token) {
    final cleanedToken = token.trim();
    if (cleanedToken.isEmpty) {
      return Options();
    }
    return Options(headers: {'Authorization': 'Bearer $cleanedToken'});
  }
}
