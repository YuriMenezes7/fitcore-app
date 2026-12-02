import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// Componentes simples, reutilizados nas páginas do FitCore.
class FitSection extends StatelessWidget {
  const FitSection({super.key, required this.child, this.padding = 18});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF383838))),
    child: child);
}

class FitHeading extends StatelessWidget {
  const FitHeading(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold,
        color: AppColors.white)),
      if (subtitle != null) ...[
        const SizedBox(height: 4), Text(subtitle!,
          style: const TextStyle(color: AppColors.muted)),
      ],
    ]);
}

class FitButton extends StatelessWidget {
  const FitButton(this.label, {super.key, required this.onPressed, this.icon});
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.check),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.red, foregroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(vertical: 15)),
    ),
  );
}

class FitHalter extends StatelessWidget {
  const FitHalter({super.key, this.color = AppColors.red, this.width = 32});
  final Color color;
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width, height: width * 0.55,
    child: FittedBox(child: Row(mainAxisSize: MainAxisSize.min, children: [
      _part(3, 11), _part(5, 20), _part(22, 4), _part(5, 20), _part(3, 11),
    ])));
  Widget _part(double w, double h) => Container(width: w, height: h, color: color);
}

void fitMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> fitConfirm(BuildContext context, String title,
    String message) async => await showDialog<bool>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: Text(title), content: Text(message),
    actions: [
      TextButton(onPressed: () => Navigator.pop(dialogContext, false),
        child: const Text('Cancelar')),
      TextButton(onPressed: () => Navigator.pop(dialogContext, true),
        child: const Text('Confirmar', style: TextStyle(color: AppColors.red))),
    ],
  ),
) ?? false;

String fitDate(String iso) {
  if (iso.length < 10) return iso;
  return '${iso.substring(8, 10)}/${iso.substring(5, 7)}/${iso.substring(0, 4)}';
}
