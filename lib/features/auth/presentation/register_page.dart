import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/auth_form_widgets.dart';
import '../../../shared/widgets/auth_layout.dart';
import '../data/auth_service.dart';
import '../logic/auth_validators.dart';
import '../logic/auth_view_model.dart';

// VIEW: formulário de criação de conta.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  late final AuthViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = context.read<AuthViewModel>();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await _model.register(
      _name.text.trim(),
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;

    if (ok) {
      showAuthMessage(context, 'E-mail cadastrado com sucesso! Faça login.');
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    } else {
      showAuthMessage(context, _model.error ?? 'Erro ao cadastrar.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: AuthCard(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const AuthHeading(
                title: 'Crie sua conta',
                description:
                    'Organize seus treinos, acompanhe seu progresso e alcance sua melhor versão.',
              ),
              const SizedBox(height: 36),
              AuthTextField(
                label: 'Nome completo',
                controller: _name,
                icon: Icons.person,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: AuthValidators.name,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                label: 'E-mail',
                controller: _email,
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: AuthValidators.email,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                label: 'Senha',
                controller: _password,
                icon: Icons.lock,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: AuthValidators.password,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                label: 'Confirmar senha',
                controller: _confirmPassword,
                icon: Icons.lock,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                // Confere se os dois campos de senha são iguais.
                validator: (value) =>
                    AuthValidators.confirmPassword(value, _password.text),
              ),
              const SizedBox(height: 39),
              ListenableBuilder(
                listenable: _model,
                builder: (context, _) => AuthPrimaryButton(
                  label: 'Criar conta',
                  loading: _model.loading,
                  onPressed: _submit,
                ),
              ),
              const SizedBox(height: 8),
              AuthFooterLink(
                text: 'Já possui uma conta?',
                linkText: 'Entrar',
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (_) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
