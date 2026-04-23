import 'package:dio/dio.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/auth_storage_service.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String email,
    required String password,
    required String deviceName,
  });

  Future<UserModel> pinLogin({
    required String email,
    required String pin,
    required String deviceName,
  });

  Future<void> logout();

  Future<UserModel> getMe();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  final AuthStorageService _authStorage;

  AuthRemoteDataSourceImpl(this._dio, this._authStorage);

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
        'device_name': deviceName,
      });
      final data = response.data as Map<String, dynamic>;
      await _authStorage.saveTokens(
        accessToken: data['access_token'] as String,
        refreshToken: data['refresh_token'] as String,
      );
      await _authStorage.saveUserEmail(email);
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.error is ServerException
          ? e.error as ServerException
          : ServerException(
              message: e.message ?? 'Login failed',
              statusCode: e.response?.statusCode,
            );
    }
  }

  @override
  Future<UserModel> pinLogin({
    required String email,
    required String pin,
    required String deviceName,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.pinLogin, data: {
        'email': email,
        'pin': pin,
        'device_name': deviceName,
      });
      final data = response.data as Map<String, dynamic>;
      await _authStorage.saveTokens(
        accessToken: data['access_token'] as String,
        refreshToken: data['refresh_token'] as String,
      );
      await _authStorage.saveUserEmail(email);
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.error is ServerException
          ? e.error as ServerException
          : ServerException(
              message: e.message ?? 'PIN login failed',
              statusCode: e.response?.statusCode,
            );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {
      // best-effort logout
    } finally {
      await _authStorage.clearAll();
    }
  }

  @override
  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get(ApiEndpoints.me);
      final data = response.data as Map<String, dynamic>;
      return UserModel.fromJson(data['data'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw e.error is ServerException
          ? e.error as ServerException
          : ServerException(
              message: e.message ?? 'Failed to get user info',
              statusCode: e.response?.statusCode,
            );
    }
  }
}
