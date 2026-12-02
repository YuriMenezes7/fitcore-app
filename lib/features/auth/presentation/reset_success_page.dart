
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/auth_form_widgets.dart';
import '../../../shared/widgets/auth_layout.dart';

// ETAPA 4 - Confirma que a senha foi alterada.
class ResetSuccessPage extends StatelessWidget {
  const ResetSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: AuthCard(
        child: SizedBox(
          height: 510,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // Círculo vermelho com check.
              Container(
                width: 105,
                height: 105,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.red,
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.check,
                  color: AppColors.red,
                  size: 73,
                ),
              ),

              const SizedBox(height: 24),

              // Título principal.
              const Text(
                'Senha',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),

              const Text(
                'atualizada!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: AppColors.red,
                ),
              ),

              const SizedBox(height: 23),

              // Mensagem de confirmação.
              const Text(
                'Sua senha foi redefinida com sucesso.\n'
                'Agora você pode fazer login com sua nova senha.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 37),

              // Botão para retornar ao Login.
              AuthPrimaryButton(
                label: 'Ir para o Login',
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
              ),

              // Distância entre o botão e o halter.
              const SizedBox(height: 30),

              // =====================================
              // HALTER VERMELHO RETO E CENTRALIZADO
              // =====================================

              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 3,
                    height: 11,
                    color: AppColors.red,
                  ),
                  Container(
                    width: 5,
                    height: 19,
                    color: AppColors.red,
                  ),
                  Container(
                    width: 22,
                    height: 3,
                    color: AppColors.red,
                  ),
                  Container(
                    width: 5,
                    height: 19,
                    color: AppColors.red,
                  ),
                  Container(
                    width: 3,
                    height: 11,
                    color: AppColors.red,
                  ),
                ],
              ),

              // =====================================
              // DISTÂNCIA ENTRE O HALTER E O NOME
              // =====================================

              const SizedBox(height: 12),

              // =====================================
              // NOME FITCORE
              // =====================================

              const Text(
                'FITCORE',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
