import 'set_record.dart';

class TrainingSession {
  final DateTime date;
  final String day;
  final List<SetRecord> records;

  TrainingSession({
    required this.date,
    required this.day,
    required this.records,
  });

  // Peso máximo de la sesión para un ejercicio
  double get maxWeight {
    if (records.isEmpty) return 0;
    return records.map((r) => r.weight).reduce((a, b) => a > b ? a : b);
  }

  // Total de series registradas
  int get totalSets => records.length;
}