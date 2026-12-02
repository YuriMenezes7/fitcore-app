// Models: traduzem o JSON retornado pelo Flask para objetos Dart.
int number(dynamic value) => value is num ? value.toInt() : int.tryParse('$value') ?? 0;
String label(dynamic value) => value?.toString() ?? '';

class ExerciseModel {
  const ExerciseModel({required this.id, required this.name, required this.group,
    required this.description, required this.isDefault});
  final int id;
  final String name, group, description;
  final bool isDefault;
  factory ExerciseModel.fromJson(Map<String, dynamic> j) => ExerciseModel(
    id: number(j['id']), name: label(j['nome']), group: label(j['grupo_muscular']),
    description: label(j['descricao']), isDefault: j['criado_por_usuario_id'] == null);
}

class WorkoutExerciseModel {
  const WorkoutExerciseModel({required this.associationId, required this.exerciseId,
    required this.name, required this.group, required this.order, required this.sets,
    required this.reps, required this.restSeconds, this.weight});
  final int associationId, exerciseId, order, sets, restSeconds;
  final String name, group, reps;
  final double? weight;
  factory WorkoutExerciseModel.fromJson(Map<String, dynamic> j) => WorkoutExerciseModel(
    associationId: number(j['associacao_id']), exerciseId: number(j['exercicio_id']),
    name: label(j['nome']), group: label(j['grupo_muscular']),
    order: number(j['ordem']), sets: number(j['series']),
    reps: label(j['repeticoes']), restSeconds: number(j['descanso_segundos']),
    weight: j['carga_kg'] == null ? null : (j['carga_kg'] as num).toDouble());
}

class WorkoutModel {
  const WorkoutModel({required this.id, required this.name, required this.description,
    this.duration, this.plannedDate, this.exercises = const []});
  final int id;
  final String name, description;
  final int? duration;
  final String? plannedDate;
  final List<WorkoutExerciseModel> exercises;
  factory WorkoutModel.fromJson(Map<String, dynamic> j) => WorkoutModel(
    id: number(j['id']), name: label(j['nome']), description: label(j['descricao']),
    duration: j['duracao_estimada_minutos'] == null ? null : number(j['duracao_estimada_minutos']),
    plannedDate: j['data_planejada']?.toString(),
    exercises: ((j['exercicios'] as List<dynamic>?) ?? const [])
      .map((e) => WorkoutExerciseModel.fromJson(Map<String, dynamic>.from(e as Map))).toList());
}

class HistoryModel {
  const HistoryModel({required this.id, required this.name, required this.date,
    this.duration, this.notes = ''});
  final int id;
  final String name, date, notes;
  final int? duration;
  factory HistoryModel.fromJson(Map<String, dynamic> j) => HistoryModel(
    id: number(j['id']), name: label(j['nome_treino']), date: label(j['concluido_em']),
    duration: j['duracao_real_minutos'] == null ? null : number(j['duracao_real_minutos']),
    notes: label(j['observacoes']));
}

class DashboardSummary {
  const DashboardSummary({this.completed = 0, this.pending = 0,
    this.planned = 0, this.week = 0});
  final int completed, pending, planned, week;
  factory DashboardSummary.fromJson(Map<String, dynamic> j) => DashboardSummary(
    completed: number(j['realizados']), pending: number(j['pendentes']),
    planned: number(j['planejados']), week: number(j['realizados_na_semana']));
}
