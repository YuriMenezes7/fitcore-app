import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/fitcore_ui.dart';
import '../../../treinos/logic/fitcore_store.dart';

// Os registros vêm exclusivamente da tabela historico_treinos pela API.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<FitcoreStore>();
    final totalMinutes = store.history.fold<int>(0, (sum, h) => sum + (h.duration ?? 0));
    return ListView(padding: const EdgeInsets.all(22), children: [
      const FitHeading('Histórico de Treinos',
        subtitle: 'Atividades concluídas e registradas no banco de dados.'),
      const SizedBox(height: 24),
      FitSection(child: Row(children: [
        const Icon(Icons.check_circle, color: AppColors.red, size: 32),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${store.history.length} treino(s) concluído(s)',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text('$totalMinutes minuto(s) registrados no total',
            style: const TextStyle(color: AppColors.muted)),
        ])),
      ])), const SizedBox(height: 22),
      if (store.loading) const LinearProgressIndicator(color: AppColors.red),
      if (store.history.isEmpty) const FitSection(child: Text(
        'Nenhum treino concluído. Abra uma ficha e toque em "Concluir treino" para registrar.')),
      ...store.history.map((h) => Padding(padding: const EdgeInsets.only(bottom: 11),
        child: FitSection(child: Row(children: [
          const Icon(Icons.check_circle_outline, color: AppColors.red),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h.name, style: const TextStyle(fontWeight: FontWeight.bold,
              fontSize: 16)),
            Text('Concluído em ${fitDate(h.date)}'
              '${h.duration == null ? '' : ' • ${h.duration} min'}',
              style: const TextStyle(color: AppColors.muted)),
            if (h.notes.isNotEmpty) Text(h.notes,
              style: const TextStyle(color: AppColors.muted)),
          ])),
        ])),
      )),
      const SizedBox(height: 16),
      OutlinedButton.icon(onPressed: store.refresh,
        icon: const Icon(Icons.refresh), label: const Text('Atualizar histórico')),
    ]);
  }
}
