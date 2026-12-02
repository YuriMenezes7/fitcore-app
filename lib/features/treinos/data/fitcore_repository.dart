// Repository: acesso centralizado aos endpoints do Flask.
import '../../../core/api_client.dart';
import '../models/fitcore_models.dart';

class FitcoreRepository {
  const FitcoreRepository(this.api);
  final ApiClient api;

  Future<List<WorkoutModel>> workouts() async {
    final j = await api.request('GET', '/treinos');
    return (j['treinos'] as List<dynamic>).map((e) =>
      WorkoutModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<WorkoutModel> workout(int id) async {
    final j = await api.request('GET', '/treinos/$id');
    return WorkoutModel.fromJson(Map<String, dynamic>.from(j['treino'] as Map));
  }

  Future<List<ExerciseModel>> exercises() async {
    final j = await api.request('GET', '/exercicios');
    return (j['exercicios'] as List<dynamic>).map((e) =>
      ExerciseModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<HistoryModel>> history() async {
    final j = await api.request('GET', '/historico');
    return (j['historico'] as List<dynamic>).map((e) =>
      HistoryModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<DashboardSummary> summary() async {
    final j = await api.request('GET', '/dashboard');
    return DashboardSummary.fromJson(Map<String, dynamic>.from(j['resumo'] as Map));
  }

  Future<void> saveWorkout({int? id, required String name, String? description,
      int? duration, String? plannedDate}) async {
    final data = <String, dynamic>{'nome': name, 'descricao': description,
      'duracao_estimada_minutos': duration, 'data_planejada': plannedDate};
    await api.request(id == null ? 'POST' : 'PUT',
      id == null ? '/treinos' : '/treinos/$id', data: data);
  }
  Future<void> deleteWorkout(int id) async {
    await api.request('DELETE', '/treinos/$id');
  }

  Future<void> saveExercise({int? id, required String name, required String group,
      String? description}) async {
    await api.request(id == null ? 'POST' : 'PUT',
      id == null ? '/exercicios' : '/exercicios/$id',
      data: {'nome': name, 'grupo_muscular': group, 'descricao': description});
  }
  Future<void> deleteExercise(int id) async {
    await api.request('DELETE', '/exercicios/$id');
  }

  Future<void> saveAssociation({required int workoutId, int? associationId,
      required int exerciseId, required int order, required int sets,
      required String reps, required int rest, double? weight}) async {
    await api.request(associationId == null ? 'POST' : 'PUT',
      associationId == null ? '/treinos/$workoutId/exercicios'
        : '/treinos/$workoutId/exercicios/$associationId', data: {
          'exercicio_id': exerciseId, 'ordem': order, 'series': sets,
          'repeticoes': reps, 'descanso_segundos': rest, 'carga_kg': weight,
        });
  }
  Future<void> deleteAssociation(int workoutId, int associationId) async {
    await api.request('DELETE', '/treinos/$workoutId/exercicios/$associationId');
  }

  Future<void> completeWorkout(int id, {int? duration, String? notes}) async {
    await api.request('POST', '/treinos/$id/concluir', data:
      {'duracao_real_minutos': duration, 'observacoes': notes});
  }
}
