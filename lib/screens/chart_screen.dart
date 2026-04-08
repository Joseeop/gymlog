import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../models/exercise.dart';
import '../providers/workout_provider.dart';

class ChartScreen extends StatefulWidget {
  final Exercise exercise;

  const ChartScreen({super.key, required this.exercise});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  List<FlSpot> _spots = [];
  List<String> _dates = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await context.read<WorkoutProvider>().getChartData(widget.exercise.id!);
    final spots = <FlSpot>[];
    final dates = <String>[];

    for (int i = 0; i < data.length; i++) {
      final row = data[i];
      spots.add(FlSpot(i.toDouble(), (row['max_weight'] as num).toDouble()));
      dates.add(row['day'] as String);
    }

    setState(() {
      _spots = spots;
      _dates = dates;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.exercise.name,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _spots.isEmpty
              ? const Center(
                  child: Text(
                    'Sin datos aún.\nRegistra tus primeras series.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white38, fontSize: 16),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PESO MÁXIMO POR SESIÓN',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_spots.isNotEmpty)
                        Text(
                          '${_spots.last.y.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            color: Color(0xFFE8FF47),
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      const Text(
                        'último registro',
                        style: TextStyle(color: Colors.white30, fontSize: 12),
                      ),
                      const SizedBox(height: 32),
                      Expanded(
                        child: LineChart(
                          LineChartData(
                            backgroundColor: Colors.transparent,
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (_) => FlLine(
                                color: Colors.white.withOpacity(0.05),
                                strokeWidth: 1,
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 40,
                                  getTitlesWidget: (v, _) => Text(
                                    '${v.toInt()}',
                                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 28,
                                  getTitlesWidget: (v, _) {
                                    final i = v.toInt();
                                    if (i >= 0 && i < _dates.length) {
                                      final parts = _dates[i].split('-');
                                      return Text(
                                        '${parts[2]}/${parts[1]}',
                                        style: const TextStyle(color: Colors.white30, fontSize: 9),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _spots,
                                isCurved: true,
                                curveSmoothness: 0.3,
                                color: const Color(0xFFE8FF47),
                                barWidth: 2.5,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                                    radius: 4,
                                    color: const Color(0xFFE8FF47),
                                    strokeWidth: 2,
                                    strokeColor: const Color(0xFF111111),
                                  ),
                                ),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: const Color(0xFFE8FF47).withOpacity(0.08),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}