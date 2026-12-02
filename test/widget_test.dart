import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitcore/app.dart';
import 'package:fitcore/core/api_client.dart';
import 'package:fitcore/features/auth/data/api_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Aplicativo inicia na tela de Login', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final api = ApiClient(client: MockClient((_) async => http.Response('{}', 200)));
    final auth = ApiAuthService(api, await SharedPreferences.getInstance());
    await tester.pumpWidget(FitCoreApp(api: api, authService: auth));
    await tester.pumpAndSettle();
    expect(find.text('Esqueceu a senha?'), findsOneWidget);
    expect(find.text('Cadastre-se'), findsOneWidget);
  });
}
