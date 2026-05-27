import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../error/exceptions.dart';

/// Thin wrapper around [Dio] shared by every remote datasource.
///
/// Centralises base URL, headers, the auth-token interceptor and the mapping
/// from [DioException] to the data-layer exceptions the repositories expect.
class ApiClient {
  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: {'Accept': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _authToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  String? _authToken;

  /// Id of the signed-in user, set on login. Used by remote datasources to
  /// scope "my" queries (the API itself scopes by company via the token).
  String? currentUserId;

  /// Stored by [AuthRemoteDataSource] after a successful login.
  void setAuthToken(String? token) => _authToken = token;

  /// Clears the in-memory session (token + identity) on logout.
  void clearSession() {
    _authToken = null;
    currentUserId = null;
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? body}) =>
      _send(() => _dio.post(path, data: body));

  Future<dynamic> put(String path, {Object? body}) =>
      _send(() => _dio.put(path, data: body));

  Future<dynamic> delete(String path) => _send(() => _dio.delete(path));

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Exception _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException();
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 401 || status == 403) return AuthException();
        return ServerException(
          'O servidor respondeu com erro.',
          statusCode: status,
        );
      default:
        return ServerException(e.message ?? 'Erro inesperado.');
    }
  }
}
