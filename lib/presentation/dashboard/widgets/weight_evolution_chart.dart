import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/user_exercise.dart';

class WeightEvolutionChart extends StatelessWidget {
  final Exercise? selectedExercise;
  final List<UserExercise> weightHistory;
  final bool isLoading;

  const WeightEvolutionChart({
    super.key,
    required this.selectedExercise,
    required this.weightHistory,
    required this.isLoading,
  });

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    if (selectedExercise == null) {
      return const Center(
        child: Text(
          'Selecciona un ejercicio para ver su evolución de peso',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (weightHistory.isEmpty) {
      return Center(
        child: Text(
          'No hay datos de peso para ${selectedExercise!.name}',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    // Preparar los datos para el gráfico
    final spots = weightHistory.asMap().entries.map((entry) {
      final index = entry.key;
      final userExercise = entry.value;
      return FlSpot(index.toDouble(), userExercise.weight);
    }).toList();

    // Calcular el rango del eje Y
    final weights = weightHistory.map((ue) => ue.weight).toList();
    final minWeight = weights.reduce((a, b) => a < b ? a : b);
    final maxWeight = weights.reduce((a, b) => a > b ? a : b);
    final minY = (minWeight * 0.9).floorToDouble();
    final maxY = (maxWeight * 1.1).ceilToDouble();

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
                if (index >= 0 && index < weightHistory.length) {
                  final userExercise = weightHistory[index];
                  return LineTooltipItem(
                    '${_formatDate(userExercise.date)}\n${userExercise.weight.toStringAsFixed(1)}kg',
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
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < weightHistory.length && index % ((weightHistory.length / 5).ceil()) == 0) {
                  final userExercise = weightHistory[index];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      _formatDate(userExercise.date),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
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
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const Text('');
                }
                return Text(
                  '${value.toStringAsFixed(1)}kg',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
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
            return FlLine(
              color: Colors.grey[300]!,
              strokeWidth: 1,
            );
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
            color: Colors.orange,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.orange,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.orange.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }
}

