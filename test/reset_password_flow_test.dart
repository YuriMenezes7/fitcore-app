// Teste da comunicação HTTP sem enviar e-mail e sem exigir MySQL local.
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitcore/core/api_client.dart';
import 'package:fitcore/features/auth/data/api_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Recuperação usa endpoints Flask e token devolvido pelo backend', () async {
    SharedPreferences.setMockInitialValues({});
    final requests = <String>[];
    final mock = MockClient((request) async {
      requests.add(request.url.path);
      final path = request.url.path;
      if (path.endsWith('/verify-code')) {
        expect(jsonDecode(request.body)['codigo'], '654321');
        return http.Response(jsonEncode({'reset_token': 'token-validado-pelo-servidor'}), 200);
      }
      if (path.endsWith('/reset-password')) {
        final json = jsonDecode(request.body) as Map<String, dynamic>;
        expect(json['reset_token'], 'token-validado-pelo-servidor');
        expect(json['nova_senha'], 'NovaSenha123');
        return http.Response('{}', 200);
      }
      return http.Response('{}', 200);
    });
    final client = ApiClient(client: mock);
    final service = ApiAuthService(client, await SharedPreferences.getInstance());
    await service.recoverPassword('ana@exemplo.com');
    await service.verifyRecoveryCode('ana@exemplo.com', '654321');
    await service.resetPassword('ana@exemplo.com', 'NovaSenha123');
    expect(requests, ['/api/auth/forgot-password', '/api/auth/verify-code',
      '/api/auth/reset-password']);
  });
}
