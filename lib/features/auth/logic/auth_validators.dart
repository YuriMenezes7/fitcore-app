// Camada LOGIC: valida os dados antes de enviar ao serviço.
// "null" significa que o campo está correto; texto indica um erro.
abstract final class AuthValidators {
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe seu nome completo.';
    if (text.split(RegExp(r'\s+')).length < 2) {
      return 'Informe nome e sobrenome.';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe seu e-mail.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
      return 'Digite um e-mail válido.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Informe sua senha.';
    if (value.length < 8) return 'A senha deve ter no mínimo 8 caracteres.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Confirme sua senha.';
    if (value != original) return 'As senhas não coincidem.';
    return null;
  }
}
