import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ActiveVsInactiveDaysChart extends StatelessWidget {
  final int activeDays;
  final int inactiveDays;
  final bool isLoading;

  const ActiveVsInactiveDaysChart({
    super.key,
    required this.activeDays,
    required this.inactiveDays,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final total = activeDays + inactiveDays;
    if (total == 0) {
      return const Center(
        child: Text(
          'No hay datos para mostrar',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 50,
        sections: [
          PieChartSectionData(
            color: Colors.green,
            value: activeDays.toDouble(),
            title: 'Activos\n$activeDays',
            radius: 60,
            titleStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            color: Colors.grey,
            value: inactiveDays.toDouble(),
            title: 'Inactivos\n$inactiveDays',
            radius: 60,
            titleStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

