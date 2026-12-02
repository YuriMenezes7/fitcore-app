// ViewModel compartilhado pelo Provider: estado real vindo do MySQL via Flask.
import 'package:flutter/foundation.dart';
import '../data/fitcore_repository.dart';
import '../models/fitcore_models.dart';

class FitcoreStore extends ChangeNotifier {
  FitcoreStore(this.repo);
  final FitcoreRepository repo;
  bool loading = false;
  String? error;
  List<WorkoutModel> workouts = [];
  List<ExerciseModel> exercises = [];
  List<HistoryModel> history = [];
  DashboardSummary summary = const DashboardSummary();

  Future<void> refresh() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      // Requisições autenticadas ao Flask, cada uma devolve JSON.
      final data = await Future.wait<dynamic>([
        repo.workouts(), repo.exercises(), repo.history(), repo.summary(),
      ]);
      workouts = data[0] as List<WorkoutModel>;
      exercises = data[1] as List<ExerciseModel>;
      history = data[2] as List<HistoryModel>;
      summary = data[3] as DashboardSummary;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void clear() {
    workouts = [];
    exercises = [];
    history = [];
    summary = const DashboardSummary();
    error = null;
    notifyListeners();
  }

  Future<WorkoutModel> detail(int id) => repo.workout(id);

  // Após cada operação, atualiza o Flutter com os dados salvos no banco.
  Future<void> saveWorkout({int? id, required String name, String? description,
      int? duration, String? plannedDate}) async {
    await repo.saveWorkout(id: id, name: name, description: description,
      duration: duration, plannedDate: plannedDate);
    await refresh();
  }
  Future<void> deleteWorkout(int id) async {
    await repo.deleteWorkout(id);
    await refresh();
  }
  Future<void> saveExercise({int? id, required String name,
      required String group, String? description}) async {
    await repo.saveExercise(id: id, name: name, group: group, description: description);
    await refresh();
  }
  Future<void> deleteExercise(int id) async {
    await repo.deleteExercise(id);
    await refresh();
  }
  Future<void> saveAssociation({required int workoutId, int? associationId,
      required int exerciseId, required int order, required int sets,
      required String reps, required int rest, double? weight}) async {
    await repo.saveAssociation(workoutId: workoutId, associationId: associationId,
      exerciseId: exerciseId, order: order, sets: sets, reps: reps, rest: rest, weight: weight);
    await refresh();
  }
  Future<void> deleteAssociation(int workoutId, int associationId) async {
    await repo.deleteAssociation(workoutId, associationId);
    await refresh();
  }
  Future<void> completeWorkout(int id, {int? duration, String? notes}) async {
    await repo.completeWorkout(id, duration: duration, notes: notes);
    await refresh();
  }
}
