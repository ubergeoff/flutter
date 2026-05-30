part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial({this.isBiometricAvailable = false});
  final bool isBiometricAvailable;

  @override
  List<Object?> get props => [isBiometricAvailable];
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserModel user;

  @override
  List<Object?> get props => [user];
}

final class AuthFailedState extends AuthState {
  const AuthFailedState(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}
