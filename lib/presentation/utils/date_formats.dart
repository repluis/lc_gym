import 'package:intl/intl.dart';

/// Formatos de fecha en español. Requiere `initializeDateFormatting('es')`
/// en `main` (ver ARQUITECTURA.md §3.3).
abstract final class DateFormats {
  static const String _locale = 'es';

  /// "Lunes", "Martes"... para [weekday] 1 = lunes ... 7 = domingo.
  static String weekdayName(int weekday) {
    // 2024-01-01 fue lunes.
    final date = DateTime(2024, 1, weekday);
    return _capitalize(DateFormat.EEEE(_locale).format(date));
  }

  /// "20 dic 2026"
  static String shortDate(DateTime date) =>
      DateFormat('d MMM y', _locale).format(date).replaceAll('.', '');

  /// "00:01:35" a partir de segundos (cronómetro de serie).
  static String clock(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    return '${_two(h)}:${_two(m)}:${_two(s)}';
  }

  /// "01:35" o "1:01:35" (temporizador de descanso).
  static String countdown(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    return h > 0 ? '$h:${_two(m)}:${_two(s)}' : '${_two(m)}:${_two(s)}';
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
