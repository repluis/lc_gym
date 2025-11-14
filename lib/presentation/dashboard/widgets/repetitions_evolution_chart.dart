import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../domain/entities/user_exercise.dart';

class RepetitionsEvolutionChart extends StatelessWidget {
  final List<UserExercise> history;
  final bool isLoading;

  const RepetitionsEvolutionChart({
    super.key,
    required this.history,
    required this.isLoading,
  });

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (history.isEmpty) {
      return const Center(
        child: Text(
          'No hay datos para mostrar',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final spots = history.asMap().entries.map((entry) {
      final index = entry.key;
      final userExercise = entry.value;
      return FlSpot(index.toDouble(), userExercise.repetitions.toDouble());
    }).toList();

    final repetitions = history.map((ue) => ue.repetitions).toList();
    final minReps = repetitions.reduce((a, b) => a < b ? a : b);
    final maxReps = repetitions.reduce((a, b) => a > b ? a : b);
    final minY = (minReps * 0.9).floorToDouble();
    final maxY = (maxReps * 1.1).ceilToDouble();

    return LineChart(
      LineChartData(
        maxY: maxY,
        minY: minY > 0 ? minY : 0,
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: Colors.grey[800]!,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItems: (List<LineBarSpot> touchedSpots) {
              return touchedSpots.map((LineBarSpot touchedSpot) {
                final index = touchedSpot.x.toInt();
                if (index >= 0 && index < history.length) {
                  final userExercise = history[index];
                  return LineTooltipItem(
                    '${_formatDate(userExercise.date)}\n${userExercise.repetitions} repeticiones',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }
                return const LineTooltipItem('', TextStyle());
              }).toList();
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
                if (index >= 0 && index < history.length && index % ((history.length / 5).ceil()) == 0) {
                  final userExercise = history[index];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      _formatDate(userExercise.date),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 40,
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
                  '${value.toInt()}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) / 5,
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
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.green,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }
}

