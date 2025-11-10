class ExerciseSchedule {
  final String id;
  final String userId;
  final String exerciseId;
  final int dayOfWeek; // 1 = Monday, 2 = Tuesday, ..., 7 = Sunday
  final DateTime createdAt;
  final DateTime updatedAt;

  ExerciseSchedule({
    required this.id,
    required this.userId,
    required this.exerciseId,
    required this.dayOfWeek,
    required this.createdAt,
    required this.updatedAt,
  });

  ExerciseSchedule copyWith({
    String? id,
    String? userId,
    String? exerciseId,
    int? dayOfWeek,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExerciseSchedule(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      exerciseId: exerciseId ?? this.exerciseId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

