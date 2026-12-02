import 'package:flutter/foundation.dart';
import '../data/auth_service.dart';

// ViewModel: faz a ponte entre as páginas (VIEW) e o serviço (DATA).
// O ChangeNotifier avisa a interface quando o loading muda.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._service);

  final AuthService _service;
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;

  Future<bool> login(String email, String password) {
    return _execute(() => _service.login(email, password));
  }

  Future<bool> register(String name, String email, String password) {
    return _execute(() => _service.register(name, email, password));
  }

  Future<bool> recoverPassword(String email) {
    return _execute(() => _service.recoverPassword(email));
  }

  // Evita cliques duplicados e transforma erros em mensagens amigáveis.
  Future<bool> _execute(Future<void> Function() operation) async {
    if (_loading) return false;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await operation();
      return true;
    } on AuthException catch (exception) {
      _error = exception.message;
      return false;
    } catch (_) {
      _error = 'Ocorreu um erro inesperado.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
