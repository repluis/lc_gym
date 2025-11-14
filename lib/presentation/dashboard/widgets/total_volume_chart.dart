import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class TotalVolumeChart extends StatelessWidget {
  final Map<String, double> volumes; // exerciseId -> total volume (weight * reps * series)
  final Map<String, String> exerciseNames; // exerciseId -> name
  final bool isLoading;

  const TotalVolumeChart({
    super.key,
    required this.volumes,
    required this.exerciseNames,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (volumes.isEmpty) {
      return const Center(
        child: Text(
          'No hay datos para mostrar',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final sortedEntries = volumes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final maxVolume = sortedEntries.first.value;
    final maxY = (maxVolume * 1.2).ceilToDouble();

    final barGroups = sortedEntries.asMap().entries.map((entry) {
      final index = entry.key;
      final exerciseData = entry.value;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: exerciseData.value,
            color: Colors.indigo,
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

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
              final exerciseData = sortedEntries[groupIndex];
              final exerciseName = exerciseNames[exerciseData.key] ?? 'Ejercicio';
              return BarTooltipItem(
                '$exerciseName\n${exerciseData.value.toStringAsFixed(1)} kg',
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
                if (index >= 0 && index < sortedEntries.length) {
                  final exerciseName = exerciseNames[sortedEntries[index].key] ?? 'Ej';
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      exerciseName.length > 8 ? '${exerciseName.substring(0, 8)}...' : exerciseName,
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
                  '${value.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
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

