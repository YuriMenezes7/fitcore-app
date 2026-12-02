// Autenticação REAL: todas as operações chegam ao Flask e ao MySQL.
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/api_client.dart';
import 'auth_service.dart';

class ApiAuthService implements AuthService {
  ApiAuthService(this.api, this.preferences);
  final ApiClient api;
  final SharedPreferences preferences;
  String? _name, _email, _resetToken;

  @override
  String? get currentUserName => _name;
  @override
  String? get currentUserEmail => _email;
  @override
  bool get isAuthenticated => api.token != null && _name != null;

  // Restaura uma sessão já iniciada e confirma no banco se ainda é válida.
  Future<void> restoreSession() async {
    final saved = preferences.getString('fitcore_token');
    if (saved == null || saved.isEmpty) return;
    api.token = saved;
    try {
      final result = await api.request('GET', '/users/me');
      _readUser(result['usuario']);
    } catch (_) {
      await _clearLocalSession();
    }
  }

  void _readUser(dynamic raw) {
    if (raw is! Map) throw const AuthException('Resposta de usuário inválida.');
    _name = (raw['nome_completo'] ?? '').toString();
    _email = (raw['email'] ?? '').toString();
  }

  Future<void> _clearLocalSession() async {
    api.token = null;
    _name = null;
    _email = null;
    await preferences.remove('fitcore_token');
  }

  @override
  Future<void> login(String email, String password) async {
    try {
      final result = await api.request('POST', '/auth/login',
          data: {'email': email.trim(), 'senha': password});
      final token = result['token'];
      if (token is! String || token.isEmpty) throw const AuthException('Token não recebido.');
      api.token = token;
      _readUser(result['usuario']);
      await preferences.setString('fitcore_token', token);
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> register(String name, String email, String password) async {
    try {
      await api.request('POST', '/auth/register',
          data: {'nome_completo': name.trim(), 'email': email.trim(), 'senha': password});
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> recoverPassword(String email) async {
    _resetToken = null;
    try {
      await api.request('POST', '/auth/forgot-password', data: {'email': email.trim()});
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> verifyRecoveryCode(String email, String code) async {
    try {
      final result = await api.request('POST', '/auth/verify-code',
          data: {'email': email.trim(), 'codigo': code});
      _resetToken = result['reset_token'] as String?;
      if (_resetToken == null) throw const AuthException('Token de recuperação não recebido.');
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> resetPassword(String email, String newPassword) async {
    if (_resetToken == null) throw const AuthException('Verifique seu código novamente.');
    try {
      await api.request('POST', '/auth/reset-password', data: {
        'email': email.trim(), 'nova_senha': newPassword, 'reset_token': _resetToken,
      });
      _resetToken = null;
      await _clearLocalSession();
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> updateProfile(String name, String email) async {
    try {
      final result = await api.request('PUT', '/users/me',
          data: {'nome_completo': name.trim(), 'email': email.trim()});
      _readUser(result['usuario']);
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> deleteAccount(String password) async {
    try {
      await api.request('DELETE', '/users/me', data: {'senha': password});
      await _clearLocalSession();
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> logout() async {
    try {
      if (api.token != null) await api.request('POST', '/auth/logout');
    } catch (_) {
      // Mesmo se o servidor cair, remove o acesso local.
    } finally {
      await _clearLocalSession();
    }
  }
}
