import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthInitial()) {
    on<AuthCheckBiometricAvailability>(_onCheckBiometric);
    on<AuthLoginWithPinRequested>(_onLoginWithPin);
    on<AuthLoginWithBiometricRequested>(_onLoginWithBiometric);
    on<AuthLogoutRequested>(_onLogout);
  }

  final AuthRepository _authRepository;

  Future<void> _onCheckBiometric(
    AuthCheckBiometricAvailability event,
    Emitter<AuthState> emit,
  ) async {
    final available = await _authRepository.isBiometricAvailable();
    emit(AuthInitial(isBiometricAvailable: available));
  }

  Future<void> _onLoginWithPin(
    AuthLoginWithPinRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result =
        await _authRepository.loginWithPin(event.memberId, event.pin);

    switch (result) {
      case AuthSuccess(:final user):
        emit(AuthAuthenticated(user));
      case AuthFailure(:final message):
        emit(AuthFailedState(message));
      case AuthBiometricNotAvailable():
        emit(const AuthFailedState('Authentication not available.'));
    }
  }

  Future<void> _onLoginWithBiometric(
    AuthLoginWithBiometricRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _authRepository.loginWithBiometric();

    switch (result) {
      case AuthSuccess(:final user):
        emit(AuthAuthenticated(user));
      case AuthFailure(:final message):
        emit(AuthFailedState(message));
      case AuthBiometricNotAvailable():
        // Silently fall back — don't treat as error
        emit(const AuthInitial(isBiometricAvailable: false));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    emit(const AuthUnauthenticated());
  }
}
