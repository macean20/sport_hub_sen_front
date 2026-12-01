import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../../constants/api_constants.dart';

class AuthService {
  static const String _baseUrl = ApiConstants.baseUrl;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  Future<UserModel> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        '/api/auth/register',
        data: request.toJson(),
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: request.toJson(),
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'Connexion impossible — vérifie ta connexion internet';
    }

    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message']
          .toString()
          .replaceAll('Une erreur est survenue : ', '');
    }

    return 'Erreur ${e.response?.statusCode ?? "réseau"}: ${e.message}';
  }
}
