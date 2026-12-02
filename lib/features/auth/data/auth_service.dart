// Contrato de autenticação usado nas telas e no ViewModel.
abstract class AuthService {
  Future<void> login(String email, String password);
  Future<void> register(String name, String email, String password);
  Future<void> recoverPassword(String email);
  Future<void> verifyRecoveryCode(String email, String code);
  Future<void> resetPassword(String email, String newPassword);
  Future<void> updateProfile(String name, String email);
  Future<void> deleteAccount(String password);
  Future<void> logout();

  String? get currentUserName;
  String? get currentUserEmail;
  bool get isAuthenticated;
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}
