import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_helper.dart';

class AuthService {
  final Dio _dio = ApiHelper.createDio();

  Future<UserModel> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        '/api/auth/register',
        data: request.toJson(),
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiHelper.readError(e, 'Inscription impossible');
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
      throw ApiHelper.readError(e, 'Connexion impossible');
    }
  }
}
