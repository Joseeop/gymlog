import 'package:flutter/foundation.dart';
import '../models/exercise.dart';
import '../models/set_record.dart';
import '../database/db_helper.dart';

class WorkoutProvider extends ChangeNotifier {
  final DbHelper _db = DbHelper();

  List<Exercise> _exercises = [];

  List<Exercise> get exercises => _exercises;

  static const List<String> muscleGroups = [
    'PECHO & HOMBROS',
    'ESPALDA',
    'BRAZOS',
    'PIERNAS',
  ];

  Future<void> loadExercisesForDay(String muscleGroup) async {
    _exercises = await _db.getExercisesByDay(muscleGroup);
    notifyListeners();
  }

  Future<List<SetRecord>> getSetsForExerciseToday(int exerciseId) async {
    return await _db.getSetRecordsForExerciseAndDate(exerciseId, DateTime.now());
  }

  Future<double?> getLastWeight(int exerciseId) async {
    return await _db.getLastWeightForExercise(exerciseId);
  }

  Future<void> addSet(SetRecord record) async {
    await _db.insertSetRecord(record);
    notifyListeners();
  }

  Future<void> deleteSet(int id) async {
    await _db.deleteSetRecord(id);
    notifyListeners();
  }

  Future<List<SetRecord>> getHistory(int exerciseId) async {
    return await _db.getHistoryForExercise(exerciseId);
  }

  Future<List<Map<String, dynamic>>> getChartData(int exerciseId) async {
    return await _db.getMaxWeightPerDayForExercise(exerciseId);
  }

  Future<void> addExercise(Exercise exercise) async {
    await _db.insertExercise(exercise);
    await loadExercisesForDay(exercise.day);
  }

  Future<void> deleteExercise(int id) async {
    await _db.deleteExercise(id);
    notifyListeners();
  }
}