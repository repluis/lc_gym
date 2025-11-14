import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/user_exercise.dart';

class InitialVsCurrentWeightChart extends StatelessWidget {
  final List<Exercise> exercises;
  final Map<String, List<UserExercise>> exerciseHistory; // exerciseId -> history
  final bool isLoading;

  const InitialVsCurrentWeightChart({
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
          'No hay datos para mostrar',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Filtrar ejercicios con peso inicial
    final exercisesWithInitialWeight = exercises
        .where((e) => e.initialWeight != null && e.initialWeight! > 0)
        .toList();
    
    if (exercisesWithInitialWeight.isEmpty) {
      return const Center(
        child: Text(
          'No hay ejercicios con peso inicial definido',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final barGroups = exercisesWithInitialWeight.asMap().entries.map((entry) {
      final index = entry.key;
      final exercise = entry.value;
      final history = exerciseHistory[exercise.id] ?? [];
      
      double currentWeight = exercise.initialWeight ?? 0;
      if (history.isNotEmpty) {
        currentWeight = history.map((ue) => ue.weight).reduce((a, b) => a > b ? a : b);
      }
      
      final initialWeight = exercise.initialWeight ?? 0;

      return BarChartGroupData(
        x: index,
        groupVertically: false,
        barRods: [
          BarChartRodData(
            toY: initialWeight,
            color: Colors.blue,
            width: 15,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
          BarChartRodData(
            toY: currentWeight,
            color: Colors.green,
            width: 15,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

    final maxWeight = exercisesWithInitialWeight
        .map((e) {
          final history = exerciseHistory[e.id] ?? [];
          final current = history.isNotEmpty
              ? history.map((ue) => ue.weight).reduce((a, b) => a > b ? a : b)
              : e.initialWeight ?? 0;
          return [e.initialWeight ?? 0, current].reduce((a, b) => a > b ? a : b);
        })
        .reduce((a, b) => a > b ? a : b);
    final maxY = (maxWeight * 1.2).ceilToDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: Colors.grey[800]!,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final exercise = exercisesWithInitialWeight[groupIndex];
              final history = exerciseHistory[exercise.id] ?? [];
              final currentWeight = history.isNotEmpty
                  ? history.map((ue) => ue.weight).reduce((a, b) => a > b ? a : b)
                  : exercise.initialWeight ?? 0;
              
              if (rodIndex == 0) {
                return BarTooltipItem(
                  '${exercise.name}\nInicial: ${exercise.initialWeight?.toStringAsFixed(1)}kg',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              } else {
                return BarTooltipItem(
                  'Actual: ${currentWeight.toStringAsFixed(1)}kg',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              }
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
                if (index >= 0 && index < exercisesWithInitialWeight.length) {
                  final exercise = exercisesWithInitialWeight[index];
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
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const Text('');
                }
                return Text(
                  '${value.toStringAsFixed(1)}kg',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 5,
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

