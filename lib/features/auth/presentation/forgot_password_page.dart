import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/auth_form_widgets.dart';
import '../../../shared/widgets/auth_layout.dart';
import '../data/auth_service.dart';
import '../logic/auth_validators.dart';
import '../logic/auth_view_model.dart';

// VIEW: tela de recuperação de senha.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  late final AuthViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = context.read<AuthViewModel>();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _email.text.trim();
    final ok = await _model.recoverPassword(email);
    if (!mounted) return;

    if (ok) {
      // Depois de informar o e-mail, abre a tela dos seis dígitos.
      Navigator.pushNamed(context, '/verify-code', arguments: email);
    } else {
      showAuthMessage(
        context,
        _model.error ?? 'Não foi possível iniciar a recuperação.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: AuthCard(
        child: SizedBox(
          height: 518,
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const AuthHeading(
                  title: 'Recuperar senha',
                  description:
                      'Informe seu e-mail para receber as instruções de recuperação de senha',
                ),
                const SizedBox(height: 40),
                AuthTextField(
                  label: 'E-mail',
                  controller: _email,
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  validator: AuthValidators.email,
                ),
                // Empurra o botão para baixo, igual ao protótipo.
                const Spacer(),
                ListenableBuilder(
                  listenable: _model,
                  builder: (context, _) => AuthPrimaryButton(
                    label: 'Enviar',
                    loading: _model.loading,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: 8),
                AuthFooterLink(
                  text: 'Voltar para o',
                  linkText: 'login',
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
      ),
    );
  }
}
