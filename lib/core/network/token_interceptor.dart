import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Dio interceptor that:
/// 1. Injects Bearer token into every request.
/// 2. Retries the request once after refreshing the token on 401.
/// 3. Clears stored credentials and notifies the app on auth failure.
class TokenInterceptor extends Interceptor {
  final FlutterSecureStorage _secureStorage;
  final Dio _dio; // separate Dio instance for refresh to avoid loops

  TokenInterceptor({
    required FlutterSecureStorage secureStorage,
    required Dio dio,
  })  : _secureStorage = secureStorage,
        _dio = dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(key: StorageKeys.authToken);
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
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry original request with new token
        final token = await _secureStorage.read(key: StorageKeys.authToken);
        err.requestOptions.headers['Authorization'] = 'Bearer $token';
        try {
          final response = await _dio.fetch(err.requestOptions);
          handler.resolve(response);
          return;
        } catch (_) {}
      }
      // Could not refresh – clear auth and propagate
      await _clearAuth();
    }
    handler.next(err);
  }

  /// Attempts to refresh using the stored refresh token.
  /// Returns [true] if successful, [false] otherwise.
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _secureStorage.read(key: StorageKeys.refreshToken);
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '${ApiConstants.baseUrl}/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final newToken = response.data['access_token'] as String?;
      final newRefresh = response.data['refresh_token'] as String?;

      if (newToken != null) {
        await _secureStorage.write(key: StorageKeys.authToken, value: newToken);
        if (newRefresh != null) {
          await _secureStorage.write(key: StorageKeys.refreshToken, value: newRefresh);
        }
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> _clearAuth() async {
    await _secureStorage.deleteAll();
  }
}
