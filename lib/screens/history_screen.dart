import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/workout_provider.dart';
import '../models/exercise.dart';
import '../models/set_record.dart';
import '../database/db_helper.dart';
import 'chart_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Exercise? _selectedExercise;
  List<Exercise> _allExercises = [];
  List<SetRecord> _history = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    final exercises = await DbHelper().getAllExercises();
    setState(() => _allExercises = exercises);
  }

  Future<void> _loadHistory(Exercise exercise) async {
    setState(() {
      _loading = true;
      _selectedExercise = exercise;
    });
    final history = await context.read<WorkoutProvider>().getHistory(exercise.id!);
    setState(() {
      _history = history;
      _loading = false;
    });
  }

  Future<void> _deleteRecord(int id) async {
    await DbHelper().deleteSetRecord(id);
    await _loadHistory(_selectedExercise!);
  }

  Future<void> _confirmDelete(SetRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Borrar registro', style: TextStyle(color: Colors.white)),
        content: Text(
          '${record.weight} kg × ${record.reps} reps',
          style: const TextStyle(color: Colors.white54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true) await _deleteRecord(record.id!);
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, List<SetRecord>> grouped = {};
    for (final r in _history) {
      final key = DateFormat('dd MMM yyyy').format(r.date);
      grouped.putIfAbsent(key, () => []).add(r);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: _selectedExercise != null
            ? [
                IconButton(
                  icon: const Icon(Icons.show_chart),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChartScreen(exercise: _selectedExercise!),
                    ),
                  ),
                ),
              ]
            : null,
      ),
      body: Row(
        children: [
          // Lista ejercicios
          SizedBox(
            width: 150,
            child: ListView.builder(
              itemCount: _allExercises.length,
              itemBuilder: (context, i) {
                final ex = _allExercises[i];
                final selected = _selectedExercise?.id == ex.id;
                return ListTile(
                  dense: true,
                  selected: selected,
                  selectedColor: const Color(0xFFE8FF47),
                  selectedTileColor: const Color(0xFFE8FF47).withOpacity(0.08),
                  title: Text(ex.name, style: const TextStyle(fontSize: 11)),
                  subtitle: Text(
                    ex.day,
                    style: const TextStyle(fontSize: 10, color: Colors.white38),
                  ),
                  onTap: () => _loadHistory(ex),
                );
              },
            ),
          ),
          const VerticalDivider(width: 1, color: Colors.white10),
          // Historial
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _selectedExercise == null
                    ? const Center(
                        child: Text(
                          'Selecciona un ejercicio',
                          style: TextStyle(color: Colors.white38),
                        ),
                      )
                    : grouped.isEmpty
                        ? const Center(
                            child: Text(
                              'Sin registros aún',
                              style: TextStyle(color: Colors.white38),
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: grouped.entries.map((entry) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      color: Color(0xFFE8FF47),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ...entry.value.map((r) => ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        title: Row(
                                          children: [
                                            Text(
                                              'Serie ${r.setNumber}  ',
                                              style: const TextStyle(
                                                color: Colors.white38,
                                                fontSize: 12,
                                              ),
                                            ),
                                            Text(
                                              '${r.weight} kg',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              ' × ${r.reps}',
                                              style: const TextStyle(
                                                color: Colors.white54,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 16,
                                            color: Colors.white24,
                                          ),
                                          onPressed: () => _confirmDelete(r),
                                        ),
                                      )),
                                  const SizedBox(height: 16),
                                ],
                              );
                            }).toList(),
                          ),
          ),
        ],
      ),
    );
  }
}