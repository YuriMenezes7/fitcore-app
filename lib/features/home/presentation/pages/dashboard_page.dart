import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/fitcore_ui.dart';
import '../../../auth/data/api_auth_service.dart';
import '../../../treinos/logic/fitcore_store.dart';
import '../../../treinos/models/fitcore_models.dart';
import '../../../treinos/presentation/workout_detail_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onOpenWorkouts});
  final VoidCallback onOpenWorkouts;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FitcoreStore>();
    final auth = context.read<ApiAuthService>();
    final firstName = (auth.currentUserName ?? 'Atleta').split(' ').first;
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final summary = store.summary;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 27, 20, 30), children: [
      if (!desktop) ...[
        const Row(mainAxisSize: MainAxisSize.min, children: [
          FitHalter(width: 38), SizedBox(width: 12),
          Text('FitCore', style: TextStyle(color: AppColors.white,
            fontWeight: FontWeight.bold, fontSize: 24)),
        ]), const SizedBox(height: 25),
      ],
      FitHeading('Olá, $firstName!', subtitle: 'Força. Foco. Evolução.'),
      const SizedBox(height: 24),
      if (store.loading) const LinearProgressIndicator(color: AppColors.red),
      if (store.error != null) ...[
        FitSection(child: Column(children: [
          Text(store.error!, style: const TextStyle(color: Colors.orangeAccent)),
          TextButton(onPressed: store.refresh, child: const Text('Tentar novamente')),
        ])), const SizedBox(height: 15),
      ],
      const Text('Resumo dos Treinos', style: TextStyle(fontSize: 18,
        fontWeight: FontWeight.bold)), const SizedBox(height: 11),
      Row(children: [
        _stat('Realizados', summary.completed, Icons.check_circle_outline),
        const SizedBox(width: 9),
        _stat('Pendentes', summary.pending, Icons.schedule),
        const SizedBox(width: 9),
        _stat('Planejados', summary.planned, Icons.calendar_month_outlined),
      ]), const SizedBox(height: 26),
      if (desktop) Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _today(context, store.workouts)),
        const SizedBox(width: 18),
        Expanded(child: _weekly(summary.week)),
      ]) else ...[
        _today(context, store.workouts), const SizedBox(height: 23),
        _weekly(summary.week),
      ],
      const SizedBox(height: 25),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Próximos Treinos', style: TextStyle(fontSize: 18,
          fontWeight: FontWeight.bold)),
        TextButton(onPressed: onOpenWorkouts, child: const Text('Ver todos')),
      ]),
      if (store.workouts.isEmpty) FitSection(child: Column(children: [
        const Text('Nenhum treino cadastrado ainda.'),
        TextButton(onPressed: onOpenWorkouts, child: const Text('Criar meu primeiro treino')),
      ])) else ...store.workouts.take(3).map((w) => Padding(
        padding: const EdgeInsets.only(bottom: 10), child: _workoutTile(context, w))),
    ]);
  }

  Widget _stat(String label, int value, IconData icon) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 3),
    decoration: BoxDecoration(color: AppColors.red,
      borderRadius: BorderRadius.circular(12)),
    child: Column(children: [Icon(icon, size: 22, color: Colors.white),
      const SizedBox(height: 6), Text('$value', style: const TextStyle(fontSize: 22,
        fontWeight: FontWeight.bold)),
      FittedBox(child: Text(label, style: const TextStyle(fontSize: 12))),
    ])));

  Widget _today(BuildContext context, List<WorkoutModel> workouts) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Treino de Hoje', style: TextStyle(fontSize: 18,
        fontWeight: FontWeight.bold)), const SizedBox(height: 11),
      FitSection(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('SEU PRÓXIMO TREINO', style: TextStyle(color: AppColors.red,
          fontWeight: FontWeight.bold)), const SizedBox(height: 8),
        Text(workouts.isEmpty ? 'Nenhum treino planejado' : workouts.first.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(workouts.isEmpty ? 'Cadastre sua primeira ficha.' :
          '${workouts.first.duration ?? 0} minutos estimados',
          style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 22),
        FitButton(workouts.isEmpty ? 'Criar treino' : 'Abrir treino',
          icon: workouts.isEmpty ? Icons.add : Icons.play_arrow,
          onPressed: workouts.isEmpty ? onOpenWorkouts : () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => WorkoutDetailPage(id: workouts.first.id)))),
      ])),
    ]);

  Widget _weekly(int count) {
    final progress = (count / 5).clamp(0.0, 1.0).toDouble();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Progresso Semanal', style: TextStyle(fontSize: 18,
        fontWeight: FontWeight.bold)), const SizedBox(height: 11),
      FitSection(child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Flexible(child: Text('Meta ilustrativa: 5 treinos/semana')),
          Text('${(progress * 100).round()}%',
            style: const TextStyle(color: AppColors.red,
              fontWeight: FontWeight.bold, fontSize: 20)),
        ]), const SizedBox(height: 19),
        ClipRRect(borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(value: progress, minHeight: 9,
            backgroundColor: const Color(0xFF444444), color: AppColors.red)),
        const SizedBox(height: 15),
        Text('$count treino(s) concluído(s) nesta semana',
          style: const TextStyle(color: AppColors.muted)),
      ])),
    ]);
  }

  Widget _workoutTile(BuildContext context, WorkoutModel workout) => FitSection(
    child: InkWell(onTap: () => Navigator.push(context,
      MaterialPageRoute(builder: (_) => WorkoutDetailPage(id: workout.id))),
      child: Row(children: [const FitHalter(width: 36), const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(workout.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(workout.duration == null ? 'Sem duração definida' :
            '${workout.duration} min', style: const TextStyle(color: AppColors.muted)),
        ])), const Icon(Icons.chevron_right, color: AppColors.red)])));
}
