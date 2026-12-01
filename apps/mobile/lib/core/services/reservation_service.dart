import 'package:dio/dio.dart';
import '../models/reservation_model.dart';
import '../models/disponibilite_model.dart';
import '../../constants/api_constants.dart';

class ReservationService {
  static final String _baseUrl = ApiConstants.baseUrl;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // Créer une réservation
  Future<Map<String, dynamic>> reserver(
    ReservationModel reservation,
    String token,
  ) async {
    try {
      final response = await _dio.post(
        '/api/reservations',
        data: reservation.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data as Map<String, dynamic>;

      // ===================
      // } on DioException catch (e) {
      //   if (e.response?.statusCode == 500) {
      //     final message = e.response?.data['message'] ?? '';
      //     if (message.contains('disponibilité')) {
      //       throw 'Ce créneau n\'est pas disponible';
      //     }
      //     if (message.contains('déjà réservé')) {
      //       throw 'Ce créneau est déjà réservé';
      //     }
      //   }
      //   throw 'Impossible de créer la réservation';
      // }
    } on DioException catch (e) {
      final response = e.response;
      if (response != null) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['message'] != null) {
          throw data['message'].toString();
        }
        if (response.statusMessage != null) {
          throw response.statusMessage!;
        }
      }
      throw 'Impossible de créer la réservation';
    }

    // =================
  }

  // Disponibilités d'un terrain (plages horaires configurées par le gestionnaire)
  Future<List<DisponibiliteModel>> getDisponibilites(
    int terrainId,
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/disponibilites/terrain/$terrainId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return (response.data as List)
          .map((json) => DisponibiliteModel.fromJson(json))
          .toList();
    } on DioException {
      throw 'Impossible de charger les disponibilités';
    }
  }

  // Vérifie si un créneau précis est libre (pas encore réservé)
  Future<bool> checkCreneau({
    required int terrainId,
    required String date,
    required String heureDebut,
    required String heureFin,
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/api/reservations/check',
        queryParameters: {
          'terrainId': terrainId,
          'date': date,
          'heureDebut': heureDebut,
          'heureFin': heureFin,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      // L'API retourne true si disponible, false sinon
      return response.data == true;
    } on DioException {
      return false; // En cas d'erreur, on considère le créneau indisponible
    }
  }

  // Mes réservations
  // Future<List<ReservationModel>> getMesReservations(String token) async {
  //   try {
  //     final response = await _dio.get(
  //       '/api/reservations/me',
  //       options: Options(headers: {'Authorization': 'Bearer $token'}),
  //     );
  //     return (response.data as List)
  //         .map((json) => ReservationModel.fromJson(json))
  //         .toList();
  //   } on DioException {
  //     throw 'Impossible de charger les réservations';
  //   }
  // }
  Future<List<ReservationModel>> getMesReservations(String token) async {
    try {
      final response = await _dio.get(
        '/api/reservations/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return _parseReservations(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404 || status == 204) return [];
      if (status == 403) {
        throw 'Acces aux reservations indisponible pour ce compte';
      }
      throw _readError(e, 'Impossible de charger les reservations');
    }
  }

  Future<List<ReservationModel>> getReservationsGestionnaire(
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/gestionnaire/reservations',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return _parseReservations(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final message = data is Map<String, dynamic>
          ? data['message']?.toString()
          : data?.toString();
      if (status == 404 ||
          status == 204 ||
          (message != null &&
              message.contains('/api/gestionnaire/reservations')) ||
          (message != null && message.contains('No static resource'))) {
        return [];
      }
      throw _readError(e, 'Impossible de charger les reservations');
    }
  }

  Future<ReservationModel> annulerReservation({
    required String token,
    required int reservationId,
  }) async {
    return refuserReservation(token: token, reservationId: reservationId);
  }

  Future<ReservationModel> accepterReservation({
    required String token,
    required int reservationId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/gestionnaire/reservations/$reservationId/accepter',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return ReservationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible d accepter la reservation');
    }
  }

  Future<ReservationModel> refuserReservation({
    required String token,
    required int reservationId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/gestionnaire/reservations/$reservationId/refuser',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return ReservationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _readError(e, 'Impossible de refuser la reservation');
    }
  }

  List<ReservationModel> _parseReservations(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return data.map((json) => ReservationModel.fromJson(json)).toList();
    }
    if (data is Map<String, dynamic> && data['reservations'] != null) {
      return (data['reservations'] as List)
          .map((json) => ReservationModel.fromJson(json))
          .toList();
    }
    if (data is Map<String, dynamic> && data['content'] != null) {
      return (data['content'] as List)
          .map((json) => ReservationModel.fromJson(json))
          .toList();
    }
    return [];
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
    if (e.response?.statusCode == 403) {
      return 'Acces reserve au gestionnaire';
    }
    return fallback;
  }
}
