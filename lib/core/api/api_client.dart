import 'package:dio/dio.dart';
import '../errors/exceptions.dart';
import '../services/auth_storage_service.dart';
import 'api_endpoints.dart';

class ApiClient {
  late final Dio dio;

  ApiClient(AuthStorageService authStorage) {
    dio = Dio(BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    dio.interceptors.add(_AuthInterceptor(authStorage, dio));
  }
}

class _AuthInterceptor extends QueuedInterceptor {
  final AuthStorageService _authStorage;
  final Dio _dio;

  _AuthInterceptor(this._authStorage, this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _authStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await _authStorage.getRefreshToken();
        if (refreshToken == null) {
          await _authStorage.clearAll();
          handler.reject(err);
          return;
        }

        final refreshDio = Dio(BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          headers: {'Accept': 'application/json'},
        ));

        final response = await refreshDio.post(
          ApiEndpoints.refresh,
          data: {'refresh_token': refreshToken},
        );

        final newAccess = response.data['access_token'] as String;
        final newRefresh = response.data['refresh_token'] as String;
        await _authStorage.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );

        err.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
        final retried = await _dio.fetch(err.requestOptions);
        handler.resolve(retried);
        return;
      } catch (_) {
        await _authStorage.clearAll();
      }
    }
    handler.next(_mapError(err));
  }

  DioException _mapError(DioException err) {
    final statusCode = err.response?.statusCode;
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError) {
      return DioException(
        requestOptions: err.requestOptions,
        error: const NetworkException(message: 'No internet connection.'),
        type: err.type,
      );
    }

    final message = _parseErrorMessage(err.response?.data) ??
        err.message ??
        'An error occurred';
    return DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      error: ServerException(message: message, statusCode: statusCode),
      type: err.type,
    );
  }

  String? _parseErrorMessage(dynamic data) {
    if (data == null) return null;
    if (data is Map) {
      return (data['message'] as String?) ??
          (data['error'] as String?);
    }
    return null;
  }
}
