part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthLoginWithPinRequested extends AuthEvent {
  const AuthLoginWithPinRequested({
    required this.memberId,
    required this.pin,
  });
  final String memberId;
  final String pin;
}

final class AuthLoginWithBiometricRequested extends AuthEvent {
  const AuthLoginWithBiometricRequested();
}

final class AuthCheckBiometricAvailability extends AuthEvent {
  const AuthCheckBiometricAvailability();
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
