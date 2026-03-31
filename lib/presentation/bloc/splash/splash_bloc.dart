import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'splash_event.dart';
part 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(const SplashInitial()) {
    on<SplashStarted>(_onSplashStarted);
  }

  Future<void> _onSplashStarted(
    SplashStarted event,
    Emitter<SplashState> emit,
  ) async {
    emit(const SplashLoading());

    try {
      // ── Replace this block with your real initialisation logic ──────────
      // e.g. SharedPreferences check, API health-check, token validation, etc.
      await Future.delayed(const Duration(milliseconds: 2800));

      final bool isLoggedIn = await _checkLoginStatus();
      // ────────────────────────────────────────────────────────────────────

      if (isLoggedIn) {
        emit(const SplashNavigateToHome());
      } else {
        emit(const SplashNavigateToLogin());
      }
    } catch (e) {
      emit(SplashError(e.toString()));
    }
  }

  /// Stub — replace with real auth check (SharedPreferences / secure storage).
  Future<bool> _checkLoginStatus() async {
    // Example: return prefs.getBool('isLoggedIn') ?? false;
    return false;
  }
}
