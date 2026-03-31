import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/entities.dart';
import '../repositories/auth_repository.dart';
import '../repositories/membership_repository.dart';

// ─────────────────────────────────────────
// BASE USE CASE
// ─────────────────────────────────────────

/// Base class for use cases with a single [Params] input.
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Marker class for use cases that require no parameters.
class NoParams {}

// ─────────────────────────────────────────
// AUTH USE CASES
// ─────────────────────────────────────────

/// Logs in using phone/email, password, and captcha.
class LoginUseCase extends UseCase<UserSession, LoginParams> {
  final AuthRepository _repository;
  LoginUseCase(this._repository);

  @override
  Future<Either<Failure, UserSession>> call(LoginParams params) {
    return _repository.login(
      credential: params.credential,
      password: params.password,
      captcha: params.captcha,
    );
  }
}

class LoginParams {
  final String credential;
  final String password;
  final String captcha;

  const LoginParams({
    required this.credential,
    required this.password,
    required this.captcha,
  });
}

/// Sends OTP to a mobile number.
class SendOtpUseCase extends UseCase<bool, SendOtpParams> {
  final AuthRepository _repository;
  SendOtpUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(SendOtpParams params) {
    return _repository.sendOtp(mobile: params.mobile);
  }
}

class ResendOtpUseCase extends UseCase<bool, SendOtpParams> {
  final AuthRepository _repository;
  ResendOtpUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(SendOtpParams params) {
    return _repository.sendOtp(mobile: params.mobile);
  }
}

class SendOtpParams {
  final String mobile;
  const SendOtpParams({required this.mobile});
}

/// Verifies the OTP and returns a [UserSession] on success.
class VerifyOtpUseCase extends UseCase<UserSession, VerifyOtpParams> {
  final AuthRepository _repository;
  VerifyOtpUseCase(this._repository);

  @override
  Future<Either<Failure, UserSession>> call(VerifyOtpParams params) {
    return _repository.verifyOtp(mobile: params.mobile, otp: params.otp);
  }
}

class VerifyOtpParams {
  final String mobile;
  final String otp;
  const VerifyOtpParams({required this.mobile, required this.otp});
}

// ─────────────────────────────────────────
// MEMBERSHIP USE CASES
// ─────────────────────────────────────────

/// Submits the complete membership enrollment.
class SubmitMembershipUseCase extends UseCase<String, MembershipEnrollment> {
  final MembershipRepository _repository;
  SubmitMembershipUseCase(this._repository);

  @override
  Future<Either<Failure, String>> call(MembershipEnrollment params) {
    return _repository.submitMembership(params);
  }
}

/// Uploads a single document.
class UploadDocumentUseCase
    extends UseCase<UploadedDocument, UploadedDocument> {
  final MembershipRepository _repository;
  UploadDocumentUseCase(this._repository);

  @override
  Future<Either<Failure, UploadedDocument>> call(UploadedDocument params) {
    return _repository.uploadDocument(params);
  }
}

/// Confirms the registration with enrollment ID.
class ConfirmRegistrationUseCase extends UseCase<bool, ConfirmParams> {
  final MembershipRepository _repository;
  ConfirmRegistrationUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(ConfirmParams params) {
    return _repository.confirmRegistration(enrollmentId: params.enrollmentId);
  }
}

class ConfirmParams {
  final String enrollmentId;
  const ConfirmParams({required this.enrollmentId});
}
