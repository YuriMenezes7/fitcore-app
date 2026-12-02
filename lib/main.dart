import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/api_client.dart';
import 'features/auth/data/api_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final api = ApiClient();
  final auth = ApiAuthService(api, preferences);
  await auth.restoreSession();
  runApp(FitCoreApp(api: api, authService: auth));
}
