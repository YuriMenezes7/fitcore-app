import 'package:flutter_test/flutter_test.dart';
import 'package:fitcore/features/auth/logic/auth_validators.dart';

void main() {
  test('Nome exige nome e sobrenome', () {
    expect(AuthValidators.name('Ana'), isNotNull);
    expect(AuthValidators.name('Ana Souza'), isNull);
  });
  test('E-mail exige formato válido', () {
    expect(AuthValidators.email('invalido'), isNotNull);
    expect(AuthValidators.email('ana@exemplo.com'), isNull);
  });
  test('Senha exige no mínimo 8 caracteres', () {
    expect(AuthValidators.password('123456'), isNotNull);
    expect(AuthValidators.password('Senha123'), isNull);
  });
  test('Confirmação deve coincidir', () {
    expect(AuthValidators.confirmPassword('abc', 'outra'), isNotNull);
    expect(AuthValidators.confirmPassword('abc', 'abc'), isNull);
  });
}
