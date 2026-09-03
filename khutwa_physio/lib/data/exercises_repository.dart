import '../core/api_client.dart';
import '../models/exercise.dart';

/// Wraps `/api/exercises`: the exercise catalog plus the current patient's
/// per-day completion log (`GET/PATCH /api/exercises/log`).
class ExercisesRepository {
  ExercisesRepository(this._api);

  final ApiClient _api;

  Future<List<Exercise>> list({String? kind}) async {
    final query = kind != null ? '?kind=$kind' : '';
    final json = await _api.get('/exercises$query') as List<dynamic>;
    return json.map((e) => Exercise.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Exercise ids the patient has marked done for [date] (today by default).
  Future<Set<String>> dayLog({String? date}) async {
    final query = date != null ? '?date=$date' : '';
    final json = await _api.get('/exercises/log$query') as Map<String, dynamic>;
    final ids = json['doneExerciseIds'] as List<dynamic>? ?? const [];
    return ids.cast<String>().toSet();
  }

  /// Marks one exercise done/undone for today; returns the updated set.
  Future<Set<String>> toggleLog(String exerciseId, bool done) async {
    final json = await _api.patch('/exercises/log', {
      'exerciseId': exerciseId,
      'done': done,
    }) as Map<String, dynamic>;
    final ids = json['doneExerciseIds'] as List<dynamic>? ?? const [];
    return ids.cast<String>().toSet();
  }
}
