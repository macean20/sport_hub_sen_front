import 'package:dio/dio.dart';
import '../models/reservation_model.dart';
import '../models/disponibilite_model.dart';
import 'api_helper.dart';

class ReservationService {
  final Dio _dio = ApiHelper.createDio();

  Future<Map<String, dynamic>> reserver(
    ReservationModel reservation,
    String token,
  ) async {
    try {
      final response = await _dio.post(
        '/api/reservations',
        data: reservation.toJson(),
        options: ApiHelper.authOptions(token),
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de créer la réservation');
    }
  }

  Future<List<DisponibiliteModel>> getDisponibilites(
    int terrainId,
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/disponibilites/terrain/$terrainId',
        options: ApiHelper.authOptions(token),
      );
      return (response.data as List)
          .map((json) => DisponibiliteModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de charger les disponibilités');
    }
  }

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
        options: ApiHelper.authOptions(token),
      );
      return response.data == true;
    } on DioException {
      return false;
    }
  }

  Future<List<ReservationModel>> getMesReservations(String token) async {
    try {
      final response = await _dio.get(
        '/api/reservations/me',
        options: ApiHelper.authOptions(token),
      );
      return _parseReservations(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404 || status == 204) return [];
      if (status == 403) throw 'Acces aux reservations indisponible pour ce compte';
      throw ApiHelper.readError(e, 'Impossible de charger les reservations');
    }
  }

  Future<List<ReservationModel>> getReservationsGestionnaire(
    String token,
  ) async {
    try {
      final response = await _dio.get(
        '/api/gestionnaire/reservations',
        options: ApiHelper.authOptions(token),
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
      throw ApiHelper.readError(e, 'Impossible de charger les reservations');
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
        options: ApiHelper.authOptions(token),
      );
      return ReservationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible d accepter la reservation');
    }
  }

  Future<ReservationModel> refuserReservation({
    required String token,
    required int reservationId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/gestionnaire/reservations/$reservationId/refuser',
        options: ApiHelper.authOptions(token),
      );
      return ReservationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Impossible de refuser la reservation');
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
}
