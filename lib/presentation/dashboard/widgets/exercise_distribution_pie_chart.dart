import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ExerciseDistributionPieChart extends StatelessWidget {
  final Map<String, int> exerciseCounts; // exerciseId -> count
  final Map<String, String> exerciseNames; // exerciseId -> name
  final bool isLoading;

  const ExerciseDistributionPieChart({
    super.key,
    required this.exerciseCounts,
    required this.exerciseNames,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (exerciseCounts.isEmpty) {
      return const Center(
        child: Text(
          'No hay datos para mostrar',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final total = exerciseCounts.values.reduce((a, b) => a + b);
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.amber,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
    ];

    int touchedIndex = -1;

    return PieChart(
      PieChartData(
        pieTouchData: PieTouchData(
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            if (!event.isInterestedForInteractions ||
                pieTouchResponse == null ||
                pieTouchResponse.touchedSection == null) {
              touchedIndex = -1;
              return;
            }
            touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
          },
        ),
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: List.generate(exerciseCounts.length, (index) {
          final entry = exerciseCounts.entries.elementAt(index);
          final isTouched = index == touchedIndex;
          final fontSize = isTouched ? 16.0 : 14.0;
          final radius = isTouched ? 60.0 : 50.0;
          final percentage = (entry.value / total * 100).toStringAsFixed(1);

          return PieChartSectionData(
            color: colors[index % colors.length],
            value: entry.value.toDouble(),
            title: '$percentage%',
            radius: radius,
            titleStyle: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }),
      ),
      swapAnimationDuration: const Duration(milliseconds: 150),
      swapAnimationCurve: Curves.linear,
    );
  }
}

