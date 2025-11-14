import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/user_exercise.dart';

class GoalCompletionChart extends StatelessWidget {
  final List<Exercise> exercises;
  final Map<String, List<UserExercise>> exerciseHistory; // exerciseId -> history
  final bool isLoading;

  const GoalCompletionChart({
    super.key,
    required this.exercises,
    required this.exerciseHistory,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (exercises.isEmpty) {
      return const Center(
        child: Text(
          'No hay ejercicios con metas definidas',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Filtrar ejercicios con metas y calcular progreso
    final exercisesWithGoals = exercises.where((e) => e.goal != null && e.goal! > 0).toList();
    
    if (exercisesWithGoals.isEmpty) {
      return const Center(
        child: Text(
          'No hay ejercicios con metas definidas',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final barGroups = exercisesWithGoals.asMap().entries.map((entry) {
      final index = entry.key;
      final exercise = entry.value;
      final history = exerciseHistory[exercise.id] ?? [];
      
      double currentWeight = 0;
      if (history.isNotEmpty) {
        currentWeight = history.map((ue) => ue.weight).reduce((a, b) => a > b ? a : b);
      }
      
      final goal = exercise.goal ?? 0;
      final progress = goal > 0 ? (currentWeight / goal * 100).clamp(0.0, 100.0) : 0.0;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: progress,
            color: progress >= 100 ? Colors.green : (progress >= 75 ? Colors.orange : Colors.red),
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 100,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: Colors.grey[800]!,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final exercise = exercisesWithGoals[groupIndex];
              final history = exerciseHistory[exercise.id] ?? [];
              final goal = exercise.goal ?? 0;
              final currentWeight = history.isNotEmpty
                  ? history.map((ue) => ue.weight).reduce((a, b) => a > b ? a : b)
                  : 0.0;
              final progress = goal > 0 ? (currentWeight / goal * 100).clamp(0.0, 100.0) : 0.0;
              
              return BarTooltipItem(
                '${exercise.name}\nMeta: ${goal.toStringAsFixed(1)}kg\nActual: ${currentWeight.toStringAsFixed(1)}kg\n${progress.toStringAsFixed(1)}%',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < exercisesWithGoals.length) {
                  final exercise = exercisesWithGoals[index];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      exercise.name.length > 8 ? '${exercise.name.substring(0, 8)}...' : exercise.name,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 50,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const Text('');
                }
                return Text(
                  '${value.toInt()}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey[300]!, strokeWidth: 1);
          },
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(color: Colors.grey[300]!, width: 1),
            left: BorderSide(color: Colors.grey[300]!, width: 1),
          ),
        ),
        barGroups: barGroups,
      ),
    );
  }
}

