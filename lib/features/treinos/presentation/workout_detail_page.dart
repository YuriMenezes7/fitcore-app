import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/fitcore_ui.dart';
import '../logic/fitcore_store.dart';
import '../models/fitcore_models.dart';
import 'association_form_page.dart';
import 'workout_form_page.dart';

// Detalhe de um treino com associação de exercícios e conclusão real.
class WorkoutDetailPage extends StatefulWidget {
  const WorkoutDetailPage({super.key, required this.id});
  final int id;
  @override
  State<WorkoutDetailPage> createState() => _WorkoutDetailPageState();
}

class _WorkoutDetailPageState extends State<WorkoutDetailPage> {
  late Future<WorkoutModel> future;
  @override
  void initState() {
    super.initState();
    future = context.read<FitcoreStore>().detail(widget.id);
  }

  void reload() => setState(() {
    future = context.read<FitcoreStore>().detail(widget.id);
  });

  Future<void> deleteWorkout() async {
    if (!await fitConfirm(context, 'Excluir treino?',
      'A ficha e suas associações serão removidas, mas o histórico de treinos anteriores será preservado.')) return;
    if (!mounted) return;
    try {
      await context.read<FitcoreStore>().deleteWorkout(widget.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    }
  }

  Future<void> deleteAssociation(int associationId) async {
    if (!await fitConfirm(context, 'Remover exercício?',
      'O exercício será removido desta ficha, mas continuará no catálogo.')) return;
    if (!mounted) return;
    try {
      await context.read<FitcoreStore>().deleteAssociation(widget.id, associationId);
      if (mounted) reload();
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    }
  }

  Future<void> complete() async {
    final duration = TextEditingController();
    final notes = TextEditingController();
    try {
      final result = await showDialog<Map<String, dynamic>>(
        context: context, builder: (dialogContext) => AlertDialog(
          title: const Text('Concluir treino'),
          content: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: duration, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Duração real (min, opcional)')),
              TextField(controller: notes, maxLines: 2,
                decoration: const InputDecoration(labelText: 'Observações (opcional)')),
            ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar')),
            TextButton(onPressed: () {
              final raw = duration.text.trim();
              final n = raw.isEmpty ? null : int.tryParse(raw);
              if (raw.isNotEmpty && (n == null || n < 1 || n > 1440)) {
                fitMessage(dialogContext, 'Duração deve estar entre 1 e 1440.');
                return;
              }
              Navigator.pop(dialogContext, {'duration': n, 'notes': notes.text});
            }, child: const Text('Concluir')),
          ],
        ),
      );
      if (result == null || !mounted) return;
      await context.read<FitcoreStore>().completeWorkout(widget.id,
        duration: result['duration'] as int?, notes: result['notes'] as String?);
      if (mounted) fitMessage(context, 'Treino salvo no histórico do MySQL.');
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    } finally {
      duration.dispose(); notes.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalhes do Treino')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900),
      child: FutureBuilder<WorkoutModel>(future: future, builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.red));
        }
        if (snapshot.hasError) return Center(child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            Text('${snapshot.error}'),
            TextButton(onPressed: reload, child: const Text('Tentar novamente')),
          ]));
        final workout = snapshot.data!;
        return ListView(padding: const EdgeInsets.all(20), children: [
          FitHeading(workout.name,
            subtitle: workout.description.isEmpty ? 'Sua ficha de treino' : workout.description),
          const SizedBox(height: 12),
          Text('Duração estimada: ${workout.duration == null ? 'não definida' : '${workout.duration} min'}'
            '${workout.plannedDate == null ? '' : ' • Dia planejado: ${fitDate(workout.plannedDate!)}'}',
            style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 20),
          Wrap(spacing: 10, runSpacing: 8, children: [
            ElevatedButton.icon(onPressed: complete, icon: const Icon(Icons.check_circle_outline),
              label: const Text('Concluir treino'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.red,
                foregroundColor: Colors.white)),
            OutlinedButton.icon(onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(
                builder: (_) => WorkoutFormPage(workout: workout)));
              if (mounted) reload();
            }, icon: const Icon(Icons.edit), label: const Text('Editar ficha')),
            OutlinedButton.icon(onPressed: deleteWorkout,
              icon: const Icon(Icons.delete_outline), label: const Text('Excluir ficha')),
          ]), const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Exercícios da ficha', style: TextStyle(
              fontWeight: FontWeight.bold, fontSize: 19)),
            TextButton.icon(onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) =>
                AssociationFormPage(workoutId: widget.id, current: workout.exercises)));
              if (mounted) reload();
            }, icon: const Icon(Icons.add), label: const Text('Adicionar')),
          ]), const SizedBox(height: 10),
          if (workout.exercises.isEmpty) const FitSection(
            child: Text('Nenhum exercício vinculado. Use "Adicionar" para montar sua ficha.')),
          ...workout.exercises.map((ex) => Padding(
            padding: const EdgeInsets.only(bottom: 11), child: FitSection(
              child: Row(children: [
                const FitHalter(width: 34), const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${ex.order}. ${ex.name}', style: const TextStyle(
                    fontWeight: FontWeight.bold)),
                  Text('${ex.group} • ${ex.sets} séries × ${ex.reps} reps',
                    style: const TextStyle(color: AppColors.muted)),
                  Text('Descanso: ${ex.restSeconds}s${ex.weight == null ? '' : ' • Carga: ${ex.weight} kg'}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ])),
                PopupMenuButton<String>(onSelected: (v) async {
                  if (v == 'excluir') {
                    await deleteAssociation(ex.associationId);
                  } else {
                    await Navigator.push(context, MaterialPageRoute(
                      builder: (_) => AssociationFormPage(workoutId: widget.id,
                        current: workout.exercises, item: ex)));
                    if (mounted) reload();
                  }
                }, itemBuilder: (_) => const [
                  PopupMenuItem(value: 'editar', child: Text('Editar')),
                  PopupMenuItem(value: 'excluir', child: Text('Remover')),
                ]),
              ])),
          )),
        ]);
      }))),
  );
}
