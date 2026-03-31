part of 'splash_bloc.dart';

abstract class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object> get props => [];
}

/// Initial state — screen is loading / animating
class SplashInitial extends SplashState {
  const SplashInitial();
}

/// Loading state — BLoC is doing async work (fetching config, checking auth, etc.)
class SplashLoading extends SplashState {
  const SplashLoading();
}

/// Navigation states
class SplashNavigateToHome extends SplashState {
  const SplashNavigateToHome();
}

class SplashNavigateToLogin extends SplashState {
  const SplashNavigateToLogin();
}

class SplashError extends SplashState {
  final String message;
  const SplashError(this.message);

  @override
  List<Object> get props => [message];
}
