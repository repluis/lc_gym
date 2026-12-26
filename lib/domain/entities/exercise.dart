class Exercise {
  final String id;
  final String name;
  final int? minRepetitions;
  final int? maxRepetitions;
  final double? initialWeight;
  final double? maxWeight;
  final double? goal; // Meta de peso
  final String? muscleGroupId; // null = sin clasificar
  final String? equipmentId;
  final String? templateId; // plantilla del catálogo de la que salió
  final int status; // 1 = activo, 0 = eliminado
  final DateTime createdAt;
  final DateTime updatedAt;

  Exercise({
    required this.id,
    required this.name,
    this.minRepetitions,
    this.maxRepetitions,
    this.initialWeight,
    this.maxWeight,
    this.goal,
    this.muscleGroupId,
    this.equipmentId,
    this.templateId,
    this.status = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isClassified => muscleGroupId != null;

  /// Copia el ejercicio. Los campos opcionales se pueden vaciar pasando
  /// `true` en el `clear...` correspondiente (copyWith normal no admite null).
  Exercise copyWith({
    String? id,
    String? name,
    int? minRepetitions,
    int? maxRepetitions,
    double? initialWeight,
    double? maxWeight,
    double? goal,
    String? muscleGroupId,
    String? equipmentId,
    String? templateId,
    int? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearStats = false,
    bool clearGoal = false,
    bool clearMuscleGroup = false,
    bool clearEquipment = false,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      minRepetitions: clearStats ? minRepetitions : (minRepetitions ?? this.minRepetitions),
      maxRepetitions: clearStats ? maxRepetitions : (maxRepetitions ?? this.maxRepetitions),
      initialWeight: clearStats ? initialWeight : (initialWeight ?? this.initialWeight),
      maxWeight: clearStats ? maxWeight : (maxWeight ?? this.maxWeight),
      goal: clearGoal ? goal : (goal ?? this.goal),
      muscleGroupId: clearMuscleGroup ? muscleGroupId : (muscleGroupId ?? this.muscleGroupId),
      equipmentId: clearEquipment ? equipmentId : (equipmentId ?? this.equipmentId),
      templateId: templateId ?? this.templateId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
