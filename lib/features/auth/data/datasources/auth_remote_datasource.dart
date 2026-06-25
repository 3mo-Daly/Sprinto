import 'package:dio/dio.dart';
import 'package:sprinto/core/constants/api_endpoints.dart';
import 'package:sprinto/core/network/dio_error_mapper.dart';
import 'package:sprinto/features/auth/data/models/auth_response_model.dart';
import 'package:sprinto/features/auth/data/models/user_model.dart';

/// Talks to the auth endpoints. Translates every `DioException` into a typed
/// `AppException` so the repository only deals with our own error types.
abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  });

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
  });

  Future<UserModel> getCurrentUser();

  /// Invalidates the refresh token server-side. Best-effort at the call site.
  Future<void> logout(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: <String, dynamic>{'email': email, 'password': password},
      );
      return AuthResponseModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.register,
        data: <String, dynamic>{
          'name': name,
          'email': email,
          'password': password,
        },
      );
      return AuthResponseModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
      return UserModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.logout,
        data: <String, dynamic>{'refresh_token': refreshToken},
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
