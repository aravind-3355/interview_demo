import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';

// ─────────────────────────────────────────
// EVENTS
// ─────────────────────────────────────────

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

/// Triggered when the user taps the Login button.
class LoginRequested extends AuthEvent {
  final String credential;
  final String password;
  final String captcha;

  const LoginRequested({
    required this.credential,
    required this.password,
    required this.captcha,
  });

  @override
  List<Object?> get props => [credential, password, captcha];
}

/// Triggered when the user submits their mobile number for OTP.
class SendOtpRequested extends AuthEvent {
  final String mobile;
  const SendOtpRequested({required this.mobile});

  @override
  List<Object?> get props => [mobile];
}

class ResendOtpRequested extends AuthEvent {
  final String mobile;
  const ResendOtpRequested({required this.mobile});

  @override
  List<Object?> get props => [mobile];
}

/// Triggered when the user taps "OTP Verify".
class VerifyOtpRequested extends AuthEvent {
  final String mobile;
  final String otp;

  const VerifyOtpRequested({required this.mobile, required this.otp});

  @override
  List<Object?> get props => [mobile, otp];
}

/// Triggered to reset auth state (e.g. navigating back).
class AuthReset extends AuthEvent {}

// ─────────────────────────────────────────
// STATES
// ─────────────────────────────────────────

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

/// OTP has been sent to the mobile number.
class OtpSent extends AuthState {
  final String mobile;
  const OtpSent({required this.mobile});

  @override
  List<Object?> get props => [mobile];
}

class ReOtpSent extends AuthState {
  final String mobile;
  const ReOtpSent({required this.mobile});

  @override
  List<Object?> get props => [mobile];
}

/// OTP was verified; user is now authenticated.
class AuthAuthenticated extends AuthState {
  final UserSession session;
  const AuthAuthenticated({required this.session});

  @override
  List<Object?> get props => [session];
}

/// Login or registration successful.
class AuthSuccess extends AuthState {
  final UserSession session;
  const AuthSuccess({required this.session});

  @override
  List<Object?> get props => [session];
}

class AuthFailureState extends AuthState {
  final String message;
  const AuthFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

// ─────────────────────────────────────────
// BLOC
// ─────────────────────────────────────────

/// Manages authentication flow:
/// Login → Send OTP → Verify OTP → Authenticated
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final SendOtpUseCase _sendOtpUseCase;
  final ResendOtpUseCase _resendOtpUseCase;
  final VerifyOtpUseCase _verifyOtpUseCase;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required SendOtpUseCase sendOtpUseCase,
    required ResendOtpUseCase resendOtpUseCase,
    required VerifyOtpUseCase verifyOtpUseCase,
  }) : _loginUseCase = loginUseCase,
       _sendOtpUseCase = sendOtpUseCase,
       _resendOtpUseCase = resendOtpUseCase,
       _verifyOtpUseCase = verifyOtpUseCase,
       super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<SendOtpRequested>(_onSendOtpRequested);
    on<ResendOtpRequested>(_onReSendOtpRequested);
    on<VerifyOtpRequested>(_onVerifyOtpRequested);
    on<AuthReset>((_, emit) => emit(AuthInitial()));
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _loginUseCase(
      LoginParams(
        credential: event.credential,
        password: event.password,
        captcha: event.captcha,
      ),
    );
    result.fold(
      (failure) => emit(AuthFailureState(message: failure.message)),
      (session) => emit(AuthSuccess(session: session)),
    );
  }

  Future<void> _onSendOtpRequested(
    SendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _sendOtpUseCase(SendOtpParams(mobile: event.mobile));
    result.fold((failure) => emit(AuthFailureState(message: failure.message)), (
      _,
    ) {
      if (result.isRight() == true) {
        emit(OtpSent(mobile: event.mobile));
      } else {
        emit(AuthFailureState(message: "Something went Wrong"));
      }
    });
  }

  Future<void> _onReSendOtpRequested(
    ResendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _resendOtpUseCase(SendOtpParams(mobile: event.mobile));
    result.fold((failure) => emit(AuthFailureState(message: failure.message)), (
      _,
    ) {
      if (result.isRight() == true) {
        emit(ReOtpSent(mobile: event.mobile));
      } else {
        emit(AuthFailureState(message: "Something went Wrong"));
      }
    });
  }

  Future<void> _onVerifyOtpRequested(
    VerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _verifyOtpUseCase(
      VerifyOtpParams(mobile: event.mobile, otp: event.otp),
    );
    result.fold(
      (failure) {
        print(failure);
        emit(AuthFailureState(message: failure.message));
      },
      (session) {
        if (session.isSuccess == true) {
          emit(AuthAuthenticated(session: session));
        } else {
          emit(AuthFailureState(message: "Something went Wrong"));
        }
      },
    );
  }
}
