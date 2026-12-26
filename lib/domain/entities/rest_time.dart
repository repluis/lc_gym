class RestTime {
  /// Nombre del registro de descanso entre series (existe desde la v4 de la BD).
  static const String betweenSeriesName = 'descanso entre series';

  final String id;
  final String name;
  final int? hours;
  final int? minutes;
  final int? seconds;
  final DateTime createdAt;
  final DateTime updatedAt;

  RestTime({
    required this.id,
    required this.name,
    this.hours,
    this.minutes,
    this.seconds,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convierte el tiempo a segundos totales
  int get totalSeconds {
    int total = 0;
    if (hours != null) total += hours! * 3600;
    if (minutes != null) total += minutes! * 60;
    if (seconds != null) total += seconds!;
    return total;
  }

  RestTime copyWith({
    String? id,
    String? name,
    int? hours,
    int? minutes,
    int? seconds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RestTime(
      id: id ?? this.id,
      name: name ?? this.name,
      hours: hours ?? this.hours,
      minutes: minutes ?? this.minutes,
      seconds: seconds ?? this.seconds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

