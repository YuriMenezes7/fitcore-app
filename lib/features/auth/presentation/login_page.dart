
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Cores oficiais do FitCore.
import '../../../core/theme/app_theme.dart';

// Componentes reutilizáveis.
import '../../../shared/widgets/auth_form_widgets.dart';
import '../../../shared/widgets/auth_layout.dart';

// Serviço e lógica de autenticação.
import '../data/auth_service.dart';
import '../logic/auth_validators.dart';
import '../logic/auth_view_model.dart';

// =====================================================
// FITCORE - TELA DE LOGIN
// =====================================================
//
// Responsabilidades:
//
// 1. Exibir o formulário de Login.
// 2. Validar e-mail e senha.
// 3. Permitir visualizar ou ocultar a senha.
// 4. Realizar a autenticação.
// 5. Navegar para Cadastro e Recuperação.
// 6. Abrir a Home após login bem-sucedido.
//
// =====================================================

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.authService,
  });

  // Serviço de autenticação compartilhado.
  final AuthService authService;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

// =====================================================
// ESTADO DA TELA DE LOGIN
// =====================================================

class _LoginPageState extends State<LoginPage> {

  // Chave de validação do formulário.
  final _formKey = GlobalKey<FormState>();

  // Controladores dos campos.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // ViewModel responsável pela lógica.
  late final AuthViewModel _model;

  @override
  void initState() {
    super.initState();

    _model = context.read<AuthViewModel>();
  }

  @override
  void dispose() {
    // Libera os controladores da memória.
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // ===================================================
  // FUNÇÃO PARA REALIZAR LOGIN
  // ===================================================

  Future<void> _realizarLogin() async {

    // Verifica se os campos estão corretos.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Obtém os dados digitados.
    final email = _emailController.text.trim();
    final senha = _passwordController.text;

    // Solicita autenticação ao ViewModel.
    final sucesso = await _model.login(
      email,
      senha,
    );

    if (!mounted) return;

    if (sucesso) {

      // Abre a tela inicial após autenticar.
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
      );

    } else {

      // Exibe uma mensagem de erro.
      showAuthMessage(
        context,
        _model.error ??
            'Não foi possível realizar o login.',
      );
    }
  }

  // ===================================================
  // INTERFACE VISUAL DA TELA DE LOGIN
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return AuthLayout(

      // Caixa cinza-escura.
      child: AuthCard(

        child: Form(
          key: _formKey,

          child: Column(
            children: [

              // =====================================
              // TÍTULO E DESCRIÇÃO
              // =====================================

              const AuthHeading(
                title: 'Entrar',
                description:
                    'Acesse sua conta e gerencie seus '
                    'treinos, metas e evolução',
              ),

              const SizedBox(height: 43),

              // =====================================
              // AVATAR DO USUÁRIO
              // =====================================

              Container(
                width: 128,
                height: 128,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  border: Border.all(
                    color: AppColors.red,
                    width: 3,
                  ),
                ),

                child: const Icon(
                  Icons.person,
                  size: 86,
                  color: AppColors.white,
                ),
              ),

              const SizedBox(height: 18),

              // =====================================
              // CAMPO DE E-MAIL
              // =====================================

              AuthTextField(
                label: 'E-mail',

                controller: _emailController,

                icon: Icons.email,

                keyboardType:
                    TextInputType.emailAddress,

                textInputAction:
                    TextInputAction.next,

                autofillHints: const [
                  AutofillHints.email,
                ],

                validator: AuthValidators.email,
              ),

              const SizedBox(height: 17),

              // =====================================
              // CAMPO DE SENHA
              // =====================================

              AuthTextField(
                label: 'Senha',

                controller: _passwordController,

                icon: Icons.lock,

                // Ativa mostrar/ocultar senha.
                isPassword: true,

                textInputAction:
                    TextInputAction.done,

                autofillHints: const [
                  AutofillHints.password,
                ],

                validator: AuthValidators.password,
              ),

              // =====================================
              // ESQUECEU A SENHA?
              // =====================================

              Align(
                alignment: Alignment.centerRight,

                child: TextButton(
                  onPressed: () {

                    // Abre a página de recuperação.
                    Navigator.pushNamed(
                      context,
                      '/forgot-password',
                    );
                  },

                  style: TextButton.styleFrom(
                    foregroundColor:
                        AppColors.blueLink,

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 3,
                    ),

                    minimumSize: const Size(0, 32),
                  ),

                  child: const Text(
                    'Esqueceu a senha?',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ),

              const SizedBox(height: 5),

              // =====================================
              // BOTÃO ENTRAR
              // =====================================

              ListenableBuilder(
                listenable: _model,

                builder: (context, _) {
                  return AuthPrimaryButton(
                    label: 'Entrar',

                    // Exibe indicador de carregamento.
                    loading: _model.loading,

                    // Executa a função de login.
                    onPressed: _realizarLogin,
                  );
                },
              ),

              const SizedBox(height: 10),

              // =====================================
              // LINK PARA CADASTRO
              // =====================================

              AuthFooterLink(
                text: 'Não possui uma conta?',
                linkText: 'Cadastre-se',

                onTap: () {

                  // Abre a tela de cadastro.
                  Navigator.pushNamed(
                    context,
                    '/register',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
