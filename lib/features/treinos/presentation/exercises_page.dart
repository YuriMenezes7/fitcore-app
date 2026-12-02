import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/fitcore_ui.dart';
import '../logic/fitcore_store.dart';
import '../models/fitcore_models.dart';
import 'exercise_form_page.dart';

class ExercisesPage extends StatelessWidget {
  const ExercisesPage({super.key});

  Future<void> remove(BuildContext context, ExerciseModel exercise) async {
    if (!await fitConfirm(context, 'Excluir exercício?',
      'Essa exclusão não pode ser desfeita. Exercícios usados em treinos precisam ser removidos da ficha antes.')) return;
    if (!context.mounted) return;
    final store = context.read<FitcoreStore>();
    try {
      await store.deleteExercise(exercise.id);
      if (context.mounted) fitMessage(context, 'Exercício excluído.');
    } catch (e) {
      if (context.mounted) fitMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FitcoreStore>();
    return Scaffold(appBar: AppBar(title: const Text('Catálogo de Exercícios')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.red, foregroundColor: Colors.white,
        onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ExerciseFormPage())),
        icon: const Icon(Icons.add), label: const Text('Cadastrar')),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 14, 18, 90), children: [
          const FitHeading('Exercícios', subtitle: 'Padrões do aplicativo e exercícios criados por você.'),
          const SizedBox(height: 20),
          if (store.exercises.isEmpty) const FitSection(
            child: Text('Nenhum exercício disponível. Confira se a API está conectada.')),
          ...store.exercises.map((exercise) => Padding(
            padding: const EdgeInsets.only(bottom: 10), child: FitSection(
              child: Row(children: [
                const FitHalter(width: 34), const SizedBox(width: 13),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${exercise.group} • ${exercise.isDefault ? 'Padrão' : 'Personalizado'}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  if (exercise.description.isNotEmpty) Text(exercise.description,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.muted)),
                ])),
                if (!exercise.isDefault) PopupMenuButton<String>(
                  onSelected: (value) => value == 'editar'
                    ? Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ExerciseFormPage(exercise: exercise)))
                    : remove(context, exercise),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'editar', child: Text('Editar')),
                    PopupMenuItem(value: 'excluir', child: Text('Excluir')),
                  ],
                ),
              ])),
          )),
        ]))),
    );
  }
}
