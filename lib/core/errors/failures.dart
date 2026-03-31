import 'package:equatable/equatable.dart';

/// Base failure class for the domain layer.
/// All specific failures extend this class.
abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

/// Network-related failures (no connectivity, timeout, etc.)
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection.', super.statusCode});
}

/// Server-side failures (4xx, 5xx HTTP errors)
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

/// Authentication failures (401, token expired)
class AuthFailure extends Failure {
  const AuthFailure({super.message = 'Session expired. Please login again.', super.statusCode = 401});
}

/// Validation failures (bad request, 422)
class ValidationFailure extends Failure {
  final Map<String, List<String>>? errors;

  const ValidationFailure({
    required super.message,
    this.errors,
    super.statusCode = 422,
  });

  @override
  List<Object?> get props => [message, statusCode, errors];
}

/// Local cache/storage failures
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Local storage error.'});
}

/// Unknown/unexpected failures
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'An unexpected error occurred.'});
}

/// ─────────────────────────────────────────
/// APP EXCEPTIONS (Data Layer)
/// ─────────────────────────────────────────

/// Base app exception used in the data layer (converted to [Failure] in repositories).
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({required this.message, this.statusCode});

  @override
  String toString() => 'AppException: $message (status: $statusCode)';
}

class NetworkException extends AppException {
  const NetworkException({super.message = 'Network error', super.statusCode});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({super.message = 'Unauthorized', super.statusCode = 401});
}

class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode});
}

class ValidationException extends AppException {
  final Map<String, List<String>>? errors;

  const ValidationException({
    required super.message,
    this.errors,
    super.statusCode = 422,
  });
}
