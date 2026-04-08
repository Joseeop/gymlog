class SetRecord {
  final int? id;
  final int exerciseId;
  final String exerciseName;
  final DateTime date;
  final int setNumber;
  final double weight;
  final int reps;
  final String? notes;

  SetRecord({
    this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.date,
    required this.setNumber,
    required this.weight,
    required this.reps,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exercise_id': exerciseId,
      'exercise_name': exerciseName,
      'date': date.toIso8601String(),
      'set_number': setNumber,
      'weight': weight,
      'reps': reps,
      'notes': notes,
    };
  }

  factory SetRecord.fromMap(Map<String, dynamic> map) {
    return SetRecord(
      id: map['id'] as int?,
      exerciseId: map['exercise_id'] as int,
      exerciseName: map['exercise_name'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
      setNumber: map['set_number'] as int,
      weight: (map['weight'] as num).toDouble(),
      reps: map['reps'] as int,
      notes: map['notes'] as String?,
    );
  }

  // Peso máximo levantado (útil para el gráfico)
  double get volume => weight * reps;
}