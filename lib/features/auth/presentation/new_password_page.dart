import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/auth_form_widgets.dart';
import '../../../shared/widgets/auth_layout.dart';
import '../data/auth_service.dart';
import '../logic/auth_validators.dart';

// ETAPA 3 - Cria a nova senha após a verificação do código.
class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({
    super.key,
    required this.authService,
    required this.email,
  });

  final AuthService authService;
  final String email;

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _loading = false;

  bool get _hasEight => _password.text.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_password.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_password.text);

  @override
  void initState() {
    super.initState();
    // Atualiza os três indicadores de segurança enquanto a senha é digitada.
    _password.addListener(_refreshRules);
  }

  void _refreshRules() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _password.removeListener(_refreshRules);
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Informe a nova senha.';
    if (!_hasEight || !_hasUppercase || !_hasNumber) {
      return 'Use 8 caracteres, uma maiúscula e um número.';
    }
    return null;
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      await widget.authService.resetPassword(widget.email, _password.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/reset-success',
        (route) => false,
      );
    } on AuthException catch (error) {
      if (mounted) showAuthMessage(context, error.message);
    } catch (_) {
      if (mounted) showAuthMessage(context, 'Não foi possível redefinir a senha.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Indicador que fica vermelho quando a regra foi atendida.
  Widget _rule(String label, bool isValid) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(
            isValid ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isValid ? AppColors.red : AppColors.muted,
            size: 17,
          ),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(color: AppColors.white, fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: AuthCard(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(Icons.lock_reset_outlined,
                  size: 72, color: AppColors.red),
              const SizedBox(height: 13),
              const Text(
                'Crie sua\nnova senha',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 31,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 13),
              const Text(
                'Escolha uma nova senha para sua conta.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.white, fontSize: 13),
              ),
              const SizedBox(height: 28),
              AuthTextField(
                label: 'Nova senha',
                controller: _password,
                icon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: _validatePassword,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                label: 'Confirmar senha',
                controller: _confirmPassword,
                icon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                validator: (value) => AuthValidators.confirmPassword(
                  value,
                  _password.text,
                ),
              ),
              const SizedBox(height: 21),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _rule('Mínimo de 8 caracteres', _hasEight),
                    _rule('Uma letra maiúscula', _hasUppercase),
                    _rule('Um número', _hasNumber),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              AuthPrimaryButton(
                label: 'Redefinir senha',
                loading: _loading,
                onPressed: _changePassword,
              ),
              const SizedBox(height: 12),
              AuthFooterLink(
                text: 'Voltar para o',
                linkText: 'login',
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
