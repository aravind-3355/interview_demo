import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/entities.dart';

/// Contract for authentication operations.
abstract class AuthRepository {
  /// Logs in with phone/email + password + captcha.
  Future<Either<Failure, UserSession>> login({
    required String credential,
    required String password,
    required String captcha,
  });

  /// Sends an OTP to the given mobile number.
  Future<Either<Failure, bool>> sendOtp({required String mobile});

  /// Verifies the OTP entered by the user.
  Future<Either<Failure, UserSession>> verifyOtp({
    required String mobile,
    required String otp,
  });

  /// Logs out and clears stored credentials.
  Future<Either<Failure, bool>> logout();
}
