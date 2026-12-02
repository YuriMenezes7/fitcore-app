import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/api_auth_service.dart';
import 'features/auth/logic/auth_view_model.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/register_page.dart';
import 'features/auth/presentation/forgot_password_page.dart';
import 'features/auth/presentation/verify_code_page.dart';
import 'features/auth/presentation/new_password_page.dart';
import 'features/auth/presentation/reset_success_page.dart';
import 'features/home/presentation/home_page.dart';
import 'features/treinos/data/fitcore_repository.dart';
import 'features/treinos/logic/fitcore_store.dart';

// Provider e MVVM compartilham o estado das operações por toda a aplicação.
class FitCoreApp extends StatelessWidget {
  const FitCoreApp({super.key, required this.api, required this.authService});
  final ApiClient api;
  final ApiAuthService authService;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<ApiAuthService>.value(value: authService),
      ChangeNotifierProvider<AuthViewModel>(create: (_) => AuthViewModel(authService)),
      ChangeNotifierProvider<FitcoreStore>(
        create: (_) => FitcoreStore(FitcoreRepository(api))),
    ],
    child: MaterialApp(
      title: 'FitCore', debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: authService.isAuthenticated ? '/home' : '/login',
      routes: {
        '/login': (_) => LoginPage(authService: authService),
        '/register': (_) => RegisterPage(authService: authService),
        '/forgot-password': (_) => ForgotPasswordPage(authService: authService),
        '/verify-code': (context) => VerifyCodePage(authService: authService,
          email: ModalRoute.of(context)!.settings.arguments as String),
        '/new-password': (context) => NewPasswordPage(authService: authService,
          email: ModalRoute.of(context)!.settings.arguments as String),
        '/reset-success': (_) => const ResetSuccessPage(),
        '/home': (_) => HomePage(authService: authService),
      },
    ),
  );
}
