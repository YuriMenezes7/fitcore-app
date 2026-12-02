import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// Campo reaproveitado para nome, e-mail, senha e confirmação.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.validator,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final FormFieldValidator<String>? validator;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label,
            style: const TextStyle(color: AppColors.white, fontSize: 13)),
        const SizedBox(height: 4),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          autocorrect: !widget.isPassword,
          enableSuggestions: !widget.isPassword,
          // A senha fica escondida até a pessoa tocar no ícone do olho.
          obscureText: widget.isPassword && !_showPassword,
          style: const TextStyle(color: AppColors.white, fontSize: 14),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Digite',
            hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            prefixIcon: Icon(widget.icon, size: 20, color: AppColors.white),
            prefixIconConstraints: const BoxConstraints(minWidth: 38),
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: _showPassword ? 'Ocultar senha' : 'Mostrar senha',
                    onPressed: () => setState(() {
                      _showPassword = !_showPassword;
                    }),
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                      size: 19,
                      color: AppColors.white,
                    ),
                  )
                : null,
            border: _border(AppColors.white),
            enabledBorder: _border(AppColors.white),
            focusedBorder: _border(AppColors.red, width: 1.5),
            errorBorder: _border(AppColors.red),
            focusedErrorBorder: _border(AppColors.red, width: 1.5),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: color, width: width),
      );
}

// Botão vermelho principal: Entrar, Criar conta ou Enviar.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 232,
      height: 60,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(label, style: const TextStyle(fontSize: 22)),
      ),
    );
  }
}

// Link menor, como "Já possui conta? Entrar".
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.text,
    required this.linkText,
    required this.onTap,
  });

  final String text;
  final String linkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(text, style: const TextStyle(color: AppColors.white, fontSize: 13)),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(linkText,
                style: const TextStyle(color: AppColors.blueLink, fontSize: 13)),
          ),
        ),
      ],
    );
  }
}

// Mostra uma mensagem na parte inferior da tela (SnackBar).
void showAuthMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
