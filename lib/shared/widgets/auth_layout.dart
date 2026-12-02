import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// Estrutura comum às telas: fundo decorado, logotipo e conteúdo.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Linhas vermelhas feitas com Flutter, sem precisar de imagem.
          const Positioned.fill(child: CustomPaint(painter: _RedLinesPainter())),
          SafeArea(
            child: SingleChildScrollView(
              // Evita que o teclado cubra os campos no celular.
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 30),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      const FitCoreBrand(),
                      const SizedBox(height: 43),
                      child, // Cada tela injeta aqui seu próprio formulário.
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Ícone, nome e slogan que aparecem nas três páginas.
class FitCoreBrand extends StatelessWidget {
  const FitCoreBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 61,
            height: 61,
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(18),
            ),
            // Halter reto, com anilhas simétricas.
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 3, height: 10, color: Colors.black),
                  const SizedBox(width: 1),
                  Container(width: 5, height: 18, color: Colors.black),
                  const SizedBox(width: 2),
                  Container(width: 18, height: 3, color: Colors.black),
                  const SizedBox(width: 2),
                  Container(width: 5, height: 18, color: Colors.black),
                  const SizedBox(width: 1),
                  Container(width: 3, height: 10, color: Colors.black),
                ],
              ),
            ),
          ),
          const SizedBox(width: 11),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'Fit', style: TextStyle(color: AppColors.white)),
                    TextSpan(text: 'Core', style: TextStyle(color: AppColors.red)),
                  ],
                ),
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              ),
              const Text(
                'Força. Foco. Evolução.',
                style: TextStyle(color: AppColors.white, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Caixa cinza que recebe os campos e botões.
class AuthCard extends StatelessWidget {
  const AuthCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}

// Título e legenda compartilhados pelas três telas.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 36, color: AppColors.white),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.white),
        ),
      ],
    );
  }
}

// Desenha a decoração do fundo, semelhante às referências enviadas.
class _RedLinesPainter extends CustomPainter {
  const _RedLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final topArea = Rect.fromLTWH(0, 0, size.width, 275);
    final glow = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.42, -0.7),
        radius: 1.1,
        colors: [Color(0x44B00000), Color(0x22080000), Colors.transparent],
        stops: [0, 0.62, 1],
      ).createShader(topArea);
    canvas.drawRect(topArea, glow);

    canvas.save();
    canvas.clipRect(topArea);
    for (var i = -5; i < 16; i++) {
      final x = i * 39.0;
      final bright = i % 4 == 0;
      final paint = Paint()
        ..color = bright ? const Color(0x99ED1111) : const Color(0x3DA50000)
        ..strokeWidth = bright ? 1.2 : 0.8;
      canvas.drawLine(Offset(x, -45), Offset(x + 200, 270), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
