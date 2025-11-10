class UserExercise {
  final String id;
  final String userId;
  final String exerciseId;
  final DateTime date;
  final String time; // Hora en formato HH:mm:ss
  final double weight;
  final int repetitions;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserExercise({
    required this.id,
    required this.userId,
    required this.exerciseId,
    required this.date,
    required this.time,
    required this.weight,
    required this.repetitions,
    required this.createdAt,
    required this.updatedAt,
  });

  UserExercise copyWith({
    String? id,
    String? userId,
    String? exerciseId,
    DateTime? date,
    String? time,
    double? weight,
    int? repetitions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserExercise(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      exerciseId: exerciseId ?? this.exerciseId,
      date: date ?? this.date,
      time: time ?? this.time,
      weight: weight ?? this.weight,
      repetitions: repetitions ?? this.repetitions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

