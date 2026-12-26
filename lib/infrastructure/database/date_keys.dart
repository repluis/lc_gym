/// Utilidades para guardar y consultar días en SQLite (ver ARQUITECTURA.md §4).
///
/// `user_exercise.date` guarda el ISO completo de medianoche
/// (`2026-12-20T00:00:00.000`). Comparar contra claves `YYYY-MM-DD` con un
/// rango semiabierto funciona tanto para ese formato como para `YYYY-MM-DD`
/// puro, y permite usar los índices.
class DateKeys {
  /// Clave `YYYY-MM-DD` del día (hora local).
  static String day(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Rango semiabierto [inicio, fin) que cubre el día completo.
  static (String start, String end) dayRange(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    return (day(start), day(end));
  }
}
