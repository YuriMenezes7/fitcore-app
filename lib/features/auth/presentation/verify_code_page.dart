import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/auth_form_widgets.dart';
import '../../../shared/widgets/auth_layout.dart';
import '../data/auth_service.dart';

// ETAPA 2 - Código de verificação com seis números.
// As seis caixas compartilham um único TextField: isso permite colar
// o código completo e facilita digitar no teclado do celular.
class VerifyCodePage extends StatefulWidget {
  const VerifyCodePage({
    super.key,
    required this.authService,
    required this.email,
  });

  final AuthService authService;
  final String email;

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  final _codeController = TextEditingController();
  final _codeFocus = FocusNode();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Atualiza o desenho quando a caixa recebe/perde foco.
    _codeFocus.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _codeFocus.removeListener(_refresh);
    _codeController.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  Future<void> _confirmCode() async {
    if (_codeController.text.length != 6) {
      showAuthMessage(context, 'Digite os 6 números do código.');
      return;
    }

    setState(() => _loading = true);
    try {
      await widget.authService.verifyRecoveryCode(
        widget.email,
        _codeController.text,
      );
      if (!mounted) return;
      Navigator.pushNamed(context, '/new-password', arguments: widget.email);
    } on AuthException catch (error) {
      if (mounted) showAuthMessage(context, error.message);
    } catch (_) {
      if (mounted) showAuthMessage(context, 'Não foi possível verificar o código.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resendCode() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await widget.authService.recoverPassword(widget.email);
      if (!mounted) return;
      _codeController.clear();
      setState(() {});
      showAuthMessage(context, 'Novo código solicitado. Confira seu e-mail (ou o terminal Flask no modo de teste).');
    } on AuthException catch (error) {
      if (mounted) showAuthMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Desenha seis espaços, mas deixa um TextField real receber a digitação.
  Widget _codeBoxes() {
    final code = _codeController.text;
    return SizedBox(
      height: 60,
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: 'Código de verificação com seis dígitos',
              child: TextField(
                controller: _codeController,
                focusNode: _codeFocus,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                // O texto digitado aparece nas caixas desenhadas por cima.
                style: const TextStyle(color: Colors.transparent, fontSize: 1),
                showCursor: false,
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _confirmCode(),
              ),
            ),
          ),
          IgnorePointer(
            child: Row(
              children: List.generate(6, (index) {
                final hasDigit = index < code.length;
                final isActive = _codeFocus.hasFocus && index == code.length;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Container(
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: (hasDigit || isActive)
                              ? AppColors.red
                              : AppColors.muted,
                          width: (hasDigit || isActive) ? 1.7 : 1,
                        ),
                      ),
                      child: Text(
                        hasDigit ? code[index] : (isActive ? '|' : ''),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: AuthCard(
        child: SizedBox(
          height: 525,
          child: Column(
            children: [
              const Icon(Icons.mark_email_read_outlined,
                  color: AppColors.red, size: 74),
              const SizedBox(height: 18),
              const Text(
                'Verifique seu\ncódigo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 31,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Informe os 6 números do código de verificação para ${widget.email}.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.white, fontSize: 13),
              ),
              const SizedBox(height: 28),
              _codeBoxes(),
              const SizedBox(height: 12),
              // O texto informa claramente que não houve envio real de e-mail.
              const Text(
                'Confira seu e-mail. Se o servidor estiver em modo de teste,\nveja o código no terminal do Flask.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const Spacer(),
              AuthPrimaryButton(
                label: 'Confirmar código',
                loading: _loading,
                onPressed: _confirmCode,
              ),
              const SizedBox(height: 15),
              AuthFooterLink(
                text: 'Não recebeu o código?',
                linkText: 'Reenviar',
                onTap: _resendCode,
              ),
              const SizedBox(height: 2),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Voltar',
                    style: TextStyle(color: AppColors.muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
