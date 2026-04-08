import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import '../models/exercise.dart';
import '../models/set_record.dart';
import '../database/db_helper.dart';
import 'chart_screen.dart';
import 'dart:math';

class SessionScreen extends StatelessWidget {
  final String dayName;
  final String dayLabel;
  final Color accentColor;

  const SessionScreen({
    super.key,
    required this.dayName,
    required this.dayLabel,
    this.accentColor = const Color(0xFFE8FF47),
  });

  @override
  Widget build(BuildContext context) {
    final exercises = context.watch<WorkoutProvider>().exercises;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dayName,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: accentColor,
                letterSpacing: 3,
              ),
            ),
            Text(
              dayLabel,
              style: const TextStyle(fontSize: 11, color: Colors.white38),
            ),
          ],
        ),
      ),
      body: exercises.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                return _ExerciseCard(exercise: exercises[index]);
              },
            ),
    );
  }
}

const List<String> _quotes = [
  "YEAH BUDDY! 🔥",
  "LIGHTWEIGHT BABY! 💪",
  "AIN'T NOTHIN' BUT A PEANUT!",
  "ONE MORE REP. THAT'S ALL IT TAKES.",
  "PAIN IS TEMPORARY. GLORY IS FOREVER.",
  "YOU CAN DO IT!",
  "HEAVY WEIGHT. HEAVY MIND. LET'S GO.",
  "THAT'S HOW CHAMPIONS ARE MADE.",
  "NO PAIN, NO GAIN. SIMPLE AS THAT.",
  "YOU DIDN'T COME THIS FAR TO ONLY COME THIS FAR.",
  "LIGHT WEIGHT! NOW ADD MORE PLATES.",
  "EVERYBODY WANNA BE A BODYBUILDER...",
  "GET SOME! 💥",
  "BEAST MODE: ACTIVATED.",
  "ONE SET CLOSER TO GREATNESS.",
];

class _ExerciseCard extends StatefulWidget {
  final Exercise exercise;
  const _ExerciseCard({required this.exercise});

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  List<SetRecord> _sets = [];
  double _weight = 0;
  int _reps = 10;
  bool _expanded = false;
  double _currentPR = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<WorkoutProvider>();
    final sets = await provider.getSetsForExerciseToday(widget.exercise.id!);
    final lastWeight = await provider.getLastWeight(widget.exercise.id!);
    final pr = await DbHelper().getPersonalRecord(widget.exercise.id!);
    setState(() {
      _sets = sets;
      _weight = lastWeight ?? 20.0;
      _currentPR = pr;
    });
  }

  Future<void> _saveSet() async {
    final provider = context.read<WorkoutProvider>();

    // ¿Es nuevo récord?
    final isNewPR = _weight > _currentPR;

    final record = SetRecord(
      exerciseId: widget.exercise.id!,
      exerciseName: widget.exercise.name,
      date: DateTime.now(),
      setNumber: _sets.length + 1,
      weight: _weight,
      reps: _reps,
    );
    await provider.addSet(record);
    await _loadData();

    if (!mounted) return;

    if (isNewPR) {
      // Vibración especial para PR
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      HapticFeedback.heavyImpact();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '🏆  NEW PERSONAL RECORD!  🏆',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: Colors.black,
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          backgroundColor: const Color(0xFFFFD700), // Dorado para PR
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } else {
      // Frase normal
      HapticFeedback.lightImpact();
      final quote = _quotes[Random().nextInt(_quotes.length)];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            quote,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: Colors.black,
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
          backgroundColor: const Color(0xFFE8FF47),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _deleteSet(int id) async {
    await context.read<WorkoutProvider>().deleteSet(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _sets.isNotEmpty
              ? const Color(0xFFE8FF47).withOpacity(0.3)
              : Colors.white10,
        ),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.exercise.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                        if (widget.exercise.notes != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              widget.exercise.notes!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white38,
                              ),
                            ),
                          ),
                        // Muestra el PR actual si existe
                        if (_currentPR > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                const Text('🏆 ', style: TextStyle(fontSize: 10)),
                                Text(
                                  'PR: ${_currentPR.toStringAsFixed(1)} kg',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFFFD700),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_sets.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8FF47).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_sets.length} sets',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFFE8FF47),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.show_chart, size: 18, color: Colors.white38),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChartScreen(exercise: widget.exercise),
                      ),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white38,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Panel expandible
          if (_expanded) ...[
            const Divider(color: Colors.white10, height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (_sets.isNotEmpty) ...[
                    ...List.generate(
                      _sets.length,
                      (i) => _SetRow(
                        set: _sets[i],
                        onDelete: () => _deleteSet(_sets[i].id!),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _StepperField(
                          label: 'KG',
                          value: _weight,
                          step: 2.5,
                          decimals: 1,
                          onChanged: (v) => setState(() => _weight = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: _StepperField(
                          label: 'REPS',
                          value: _reps.toDouble(),
                          step: 1,
                          decimals: 0,
                          onChanged: (v) => setState(() => _reps = v.toInt()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _saveSet,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Icon(Icons.check, size: 24),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  final SetRecord set;
  final VoidCallback onDelete;

  const _SetRow({required this.set, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              '${set.setNumber}',
              style: const TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${set.weight} kg',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(width: 8),
          Text(
            '× ${set.reps}',
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close, size: 16, color: Colors.white24),
          ),
        ],
      ),
    );
  }
}

class _StepperField extends StatelessWidget {
  final String label;
  final double value;
  final double step;
  final int decimals;
  final ValueChanged<double> onChanged;

  const _StepperField({
    required this.label,
    required this.value,
    required this.step,
    required this.decimals,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => onChanged((value - step).clamp(0, 999)),
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
            child: const SizedBox(
              width: 36,
              height: 56,
              child: Icon(Icons.remove, size: 16, color: Colors.white54),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  decimals > 0
                      ? value.toStringAsFixed(decimals)
                      : value.toInt().toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.white38,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => onChanged(value + step),
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
            child: const SizedBox(
              width: 36,
              height: 56,
              child: Icon(Icons.add, size: 16, color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }
}