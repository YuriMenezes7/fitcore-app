import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/fitcore_ui.dart';
import '../logic/fitcore_store.dart';
import 'workout_form_page.dart';
import 'workout_detail_page.dart';
import 'exercises_page.dart';

class WorkoutsPage extends StatelessWidget {
  const WorkoutsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<FitcoreStore>();
    return ListView(padding: const EdgeInsets.all(22), children: [
      const FitHeading('Meus Treinos', subtitle: 'Crie e gerencie suas fichas de exercícios.'),
      const SizedBox(height: 24),
      Wrap(spacing: 12, runSpacing: 10, children: [
        ElevatedButton.icon(onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const WorkoutFormPage())),
          icon: const Icon(Icons.add), label: const Text('Novo treino'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.red,
            foregroundColor: Colors.white)),
        OutlinedButton.icon(onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ExercisesPage())),
          icon: const Icon(Icons.library_books_outlined),
          label: const Text('Catálogo de exercícios')),
      ]), const SizedBox(height: 23),
      if (store.loading) const LinearProgressIndicator(color: AppColors.red),
      if (store.error != null) ...[
        Text(store.error!, style: const TextStyle(color: Colors.orangeAccent)),
        TextButton(onPressed: store.refresh, child: const Text('Tentar novamente')),
      ],
      if (!store.loading && store.workouts.isEmpty) const FitSection(
        child: Text('Você ainda não possui treinos. Clique em "Novo treino" para começar.')),
      ...store.workouts.map((workout) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: FitSection(child: InkWell(onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => WorkoutDetailPage(id: workout.id))),
          child: Row(children: [
            const FitHalter(width: 38), const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(workout.name, style: const TextStyle(fontSize: 17,
                fontWeight: FontWeight.bold)),
              if (workout.description.isNotEmpty) Text(workout.description,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted)),
              Text(workout.duration == null ? 'Duração não definida' :
                '${workout.duration} minutos estimados',
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ])), const Icon(Icons.chevron_right, color: AppColors.red),
          ]))),
      )),
    ]);
  }
}
