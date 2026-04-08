import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/exercise.dart';
import '../models/set_record.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Inicialización según plataforma
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'gymlog.db');
    debugPrint('📂 DB PATH: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        day TEXT NOT NULL,
        notes TEXT,
        order_index INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE set_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL,
        exercise_name TEXT NOT NULL,
        date TEXT NOT NULL,
        set_number INTEGER NOT NULL,
        weight REAL NOT NULL,
        reps INTEGER NOT NULL,
        notes TEXT,
        FOREIGN KEY (exercise_id) REFERENCES exercises (id)
      )
    ''');

    await _seedExercises(db);
  }

  Future<void> _seedExercises(Database db) async {
  final exercises = [
    // PECHO & HOMBROS
    {'name': 'Press mancuernas', 'day': 'PECHO & HOMBROS', 'notes': 'Activación. 1x15, 1x12, 1x10, 1x8', 'order_index': 1},
    {'name': 'Press de banca', 'day': 'PECHO & HOMBROS', 'notes': 'Top set al fallo. Back off al 70%', 'order_index': 2},
    {'name': 'Press inclinado multipower', 'day': 'PECHO & HOMBROS', 'notes': '3x12-10-8', 'order_index': 3},
    {'name': 'Descendente press inclinado', 'day': 'PECHO & HOMBROS', 'notes': '6x8x12 bajando peso, 2 vueltas', 'order_index': 4},
    {'name': 'Press vertical + apertura poleas', 'day': 'PECHO & HOMBROS', 'notes': 'Superserie 3x10/8/8 + 12/12/12', 'order_index': 5},
    {'name': 'Laterales mancuernas sentado', 'day': 'PECHO & HOMBROS', 'notes': '3x8/12/15', 'order_index': 6},
    {'name': 'Descendente laterales sentado', 'day': 'PECHO & HOMBROS', 'notes': '10-15-20 bajando 5kg. 30s/15s descanso', 'order_index': 7},
    {'name': 'Laterales polea baja', 'day': 'PECHO & HOMBROS', 'notes': '2x12 excéntrica controlada', 'order_index': 8},
    // ESPALDA
    {'name': 'Jalón abierto', 'day': 'ESPALDA', 'notes': 'Activación. 1x15, 1x12, 1x10. Luego 2x8', 'order_index': 1},
    {'name': 'Jalón abierto descanso pausa', 'day': 'ESPALDA', 'notes': '3x6 con 10s descanso entre series', 'order_index': 2},
    {'name': 'Remo gironda cerrado + pull over', 'day': 'ESPALDA', 'notes': 'Superserie 3x10/8/8 + 12 pull over', 'order_index': 3},
    {'name': 'Jalón cerrado', 'day': 'ESPALDA', 'notes': '3x10/10/8', 'order_index': 4},
    {'name': 'Remo mancuerna', 'day': 'ESPALDA', 'notes': '2x12/10 con 1s abajo. 2x8. 1x15 al 70%', 'order_index': 5},
    {'name': 'Hombro posterior máquina', 'day': 'ESPALDA', 'notes': '2x12 con 1s contracción. 2x8', 'order_index': 6},
    // BRAZOS
    {'name': 'Tirón cuerda tríceps', 'day': 'BRAZOS', 'notes': 'Activación 3x15/12/10. 1s excéntrica', 'order_index': 1},
    {'name': 'Tirón barra recta tríceps', 'day': 'BRAZOS', 'notes': '2x15/12 + 3x10/8/8. 1s contracción', 'order_index': 2},
    {'name': 'Fondos máquina + entre bancos', 'day': 'BRAZOS', 'notes': 'Superserie 3x12/8/8 + 15 con 1s abajo', 'order_index': 3},
    {'name': 'Polea tríceps tras nuca', 'day': 'BRAZOS', 'notes': '3x15. Estiramiento completo. 30s descanso', 'order_index': 4},
    {'name': 'Curl mancuerna palmas adelante', 'day': 'BRAZOS', 'notes': 'Activación 3x15/12/12', 'order_index': 5},
    {'name': 'Curl barra Z + martillo unilateral', 'day': 'BRAZOS', 'notes': 'Superserie 3x12+12/10/8', 'order_index': 6},
    {'name': 'Descendente martillo', 'day': 'BRAZOS', 'notes': '3x10/8/6 con peso alto', 'order_index': 7},
    {'name': 'Curl bíceps máquina', 'day': 'BRAZOS', 'notes': '2 descendentes de 15/12/10. 1s contracción en x10', 'order_index': 8},
    // PIERNAS
    {'name': 'Extensión cuádriceps', 'day': 'PIERNAS', 'notes': 'Activación. 1x20 medio rec, 1x20 completo, 1x15 exc, 1x12 cont', 'order_index': 1},
    {'name': 'Sentadilla', 'day': 'PIERNAS', 'notes': 'Top set progresivo. Back off 70%. Escalar semana a semana', 'order_index': 2},
    {'name': 'Prensa', 'day': 'PIERNAS', 'notes': '3x15/12/10 + 1x10/8/8 descendente. Rodillas semiflexionadas', 'order_index': 3},
    {'name': 'Extensión cuád + curl femoral sentado', 'day': 'PIERNAS', 'notes': 'Superserie 3x12/8/8 + 12', 'order_index': 4},
    {'name': 'Curl femoral sentado rest pause', 'day': 'PIERNAS', 'notes': '2x8-8 con 15s descanso', 'order_index': 5},
    {'name': 'Femoral tumbado', 'day': 'PIERNAS', 'notes': '2 descendentes de 15/12/10', 'order_index': 6},
    {'name': 'Aductores', 'day': 'PIERNAS', 'notes': 'Cerrar y abrir 20/15/12', 'order_index': 7},
  ];

  for (final e in exercises) {
    await db.insert('exercises', e);
  }
}

  // ── EXERCISES ──────────────────────────────────────────

  Future<List<Exercise>> getExercisesByDay(String day) async {
    final db = await database;
    final maps = await db.query(
      'exercises',
      where: 'day = ?',
      whereArgs: [day],
      orderBy: 'order_index ASC',
    );
    return maps.map((m) => Exercise.fromMap(m)).toList();
  }

  Future<List<Exercise>> getAllExercises() async {
    final db = await database;
    final maps = await db.query('exercises', orderBy: 'day ASC, order_index ASC');
    return maps.map((m) => Exercise.fromMap(m)).toList();
  }

  Future<int> insertExercise(Exercise exercise) async {
    final db = await database;
    return await db.insert('exercises', exercise.toMap());
  }

  Future<void> deleteExercise(int id) async {
    final db = await database;
    await db.delete('exercises', where: 'id = ?', whereArgs: [id]);
    await db.delete('set_records', where: 'exercise_id = ?', whereArgs: [id]);
  }

  // ── SET RECORDS ────────────────────────────────────────

  Future<int> insertSetRecord(SetRecord record) async {
    final db = await database;
    return await db.insert('set_records', record.toMap());
  }

  Future<List<SetRecord>> getSetRecordsForExerciseAndDate(
    int exerciseId,
    DateTime date,
  ) async {
    final db = await database;
    final dateStr = date.toIso8601String().substring(0, 10);
    final maps = await db.query(
      'set_records',
      where: "exercise_id = ? AND date LIKE ?",
      whereArgs: [exerciseId, '$dateStr%'],
      orderBy: 'set_number ASC',
    );
    return maps.map((m) => SetRecord.fromMap(m)).toList();
  }

  Future<List<SetRecord>> getHistoryForExercise(int exerciseId) async {
    final db = await database;
    final maps = await db.query(
      'set_records',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      orderBy: 'date ASC, set_number ASC',
    );
    return maps.map((m) => SetRecord.fromMap(m)).toList();
  }

  Future<double?> getLastWeightForExercise(int exerciseId) async {
    final db = await database;
    final maps = await db.query(
      'set_records',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      orderBy: 'date DESC, set_number DESC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return (maps.first['weight'] as num).toDouble();
  }

  Future<void> deleteSetRecord(int id) async {
    final db = await database;
    await db.delete('set_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getMaxWeightPerDayForExercise(
    int exerciseId,
  ) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        substr(date, 1, 10) as day,
        MAX(weight) as max_weight,
        MAX(reps) as max_reps
      FROM set_records
      WHERE exercise_id = ?
      GROUP BY substr(date, 1, 10)
      ORDER BY day ASC
    ''', [exerciseId]);
    return result;
  }

  // Peso máximo histórico de un ejercicio (para detectar PR)
Future<double> getPersonalRecord(int exerciseId) async {
  final db = await database;
  final result = await db.rawQuery('''
    SELECT MAX(weight) as max_weight
    FROM set_records
    WHERE exercise_id = ?
  ''', [exerciseId]);
  if (result.isEmpty || result.first['max_weight'] == null) return 0;
  return (result.first['max_weight'] as num).toDouble();
}
}