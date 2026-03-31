import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/app_constants.dart';
import '../errors/failures.dart';
import 'token_interceptor.dart';

/// Singleton Dio client configured with:
/// - Base URL & timeouts from [ApiConstants]
/// - [TokenInterceptor] for automatic auth header injection & refresh
/// - [PrettyDioLogger] for readable console logs in debug mode
/// - Centralized error mapping via [DioErrorMapper]
class ApiClient {
  ApiClient._();

  static ApiClient? _instance;
  static ApiClient get instance => _instance ??= ApiClient._();

  late final Dio _dio;

  Dio get dio => _dio;

  /// Call once at app startup (in [ServiceLocator.init]).
  void init({required TokenInterceptor tokenInterceptor}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
        receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
        sendTimeout: const Duration(milliseconds: ApiConstants.sendTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      tokenInterceptor,
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ),
    ]);
  }
}

/// Maps [DioException] to domain [Failure] objects.
class DioErrorMapper {
  DioErrorMapper._();

  static Failure map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(message: 'Connection timed out.');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        return _handleStatusCode(e.response);
      default:
        return const UnexpectedFailure();
    }
  }

  static Failure _handleStatusCode(Response? response) {
    if (response == null) return const UnexpectedFailure();
    final message = _extractMessage(response);
    switch (response.statusCode) {
      case 400:
        return ServerFailure(message: message, statusCode: 400);
      case 401:
        return const AuthFailure();
      case 403:
        return const AuthFailure(message: 'Access denied.');
      case 404:
        return ServerFailure(message: 'Resource not found.', statusCode: 404);
      case 422:
        return ValidationFailure(
          message: message,
          errors: _extractErrors(response),
          statusCode: 422,
        );
      case 500:
      case 502:
      case 503:
        return ServerFailure(message: 'Server error. Please try again later.', statusCode: response.statusCode);
      default:
        return ServerFailure(message: message, statusCode: response.statusCode);
    }
  }

  static String _extractMessage(Response response) {
    try {
      final data = response.data;
      if (data is Map) return data['message'] as String? ?? 'An error occurred.';
    } catch (_) {}
    return 'An error occurred.';
  }

  static Map<String, List<String>>? _extractErrors(Response response) {
    try {
      final data = response.data as Map?;
      final errors = data?['errors'] as Map<String, dynamic>?;
      return errors?.map((k, v) => MapEntry(k, List<String>.from(v as List)));
    } catch (_) {
      return null;
    }
  }
}
