import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../constants/api_constants.dart';

abstract class ApiHelper {
  static VoidCallback? _onUnauthorized;

  static void setUnauthorizedCallback(VoidCallback callback) {
    _onUnauthorized = callback;
  }

  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, ErrorInterceptorHandler handler) {
          if (e.response?.statusCode == 401) {
            _onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );
    return dio;
  }

  static Options authOptions(String token) {
    final cleaned = token.trim();
    if (cleaned.isEmpty) return Options();
    return Options(headers: {'Authorization': 'Bearer $cleaned'});
  }

  static String readError(DioException e, String fallback) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connexion impossible — vérifie ta connexion internet';
    }

    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message']
          .toString()
          .replaceAll('Une erreur est survenue : ', '');
    }

    switch (e.response?.statusCode) {
      case 400:
        return data?.toString().isNotEmpty == true ? data.toString() : fallback;
      case 401:
        return 'Session expirée, reconnecte-toi';
      case 403:
        return 'Accès réservé';
      case 404:
        return 'Ressource introuvable';
      case 409:
        return 'Conflit : cette opération a déjà été effectuée';
      default:
        return fallback;
    }
  }
}
