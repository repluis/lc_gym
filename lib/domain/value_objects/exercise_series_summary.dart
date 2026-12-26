/// Resumen de todas las series activas de un ejercicio.
/// Se usa para recalcular los datos derivados del ejercicio
/// (peso inicial, peso máximo, repeticiones mín/máx).
class ExerciseSeriesSummary {
  final int seriesCount;
  final double? firstWeight; // peso de la serie más antigua
  final double? maxWeight;
  final int? minRepetitions;
  final int? maxRepetitions;

  const ExerciseSeriesSummary({
    required this.seriesCount,
    this.firstWeight,
    this.maxWeight,
    this.minRepetitions,
    this.maxRepetitions,
  });

  bool get isEmpty => seriesCount == 0;
}
