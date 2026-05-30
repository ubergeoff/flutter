import 'package:local_auth/local_auth.dart';
import '../models/user_model.dart';

sealed class AuthResult {
  const AuthResult();
}

final class AuthSuccess extends AuthResult {
  const AuthSuccess(this.user);
  final UserModel user;
}

final class AuthFailure extends AuthResult {
  const AuthFailure(this.message);
  final String message;
}

final class AuthBiometricNotAvailable extends AuthResult {
  const AuthBiometricNotAvailable();
}

abstract interface class AuthRepository {
  Future<AuthResult> loginWithPin(String memberId, String pin);
  Future<AuthResult> loginWithBiometric();
  Future<bool> isBiometricAvailable();
  Future<void> logout();
  Future<UserModel?> getStoredUser();
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<AuthResult> loginWithPin(String memberId, String pin) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock validation — any 5-digit PIN works for demo
    if (pin.length < 5) {
      return const AuthFailure('Invalid PIN. Please enter your 5-digit PIN.');
    }

    return AuthSuccess(UserModel.mock());
  }

  @override
  Future<AuthResult> loginWithBiometric() async {
    final available = await isBiometricAvailable();
    if (!available) return const AuthBiometricNotAvailable();

    final authenticated = await _localAuth.authenticate(
      localizedReason: 'Authenticate to access Discovery Life',
      options: const AuthenticationOptions(
        biometricOnly: false,
        stickyAuth: true,
      ),
    );

    if (authenticated) return AuthSuccess(UserModel.mock());
    return const AuthFailure('Biometric authentication failed.');
  }

  @override
  Future<bool> isBiometricAvailable() async {
    final canCheck = await _localAuth.canCheckBiometrics;
    final isSupported = await _localAuth.isDeviceSupported();
    return canCheck && isSupported;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<UserModel?> getStoredUser() async => null;
}
