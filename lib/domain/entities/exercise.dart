class Exercise {
  final String id;
  final String name;
  final int? minRepetitions;
  final int? maxRepetitions;
  final double? initialWeight;
  final double? maxWeight;
  final double? goal; // Meta de peso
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
    required this.createdAt,
    required this.updatedAt,
  });

  Exercise copyWith({
    String? id,
    String? name,
    int? minRepetitions,
    int? maxRepetitions,
    double? initialWeight,
    double? maxWeight,
    double? goal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      minRepetitions: minRepetitions ?? this.minRepetitions,
      maxRepetitions: maxRepetitions ?? this.maxRepetitions,
      initialWeight: initialWeight ?? this.initialWeight,
      maxWeight: maxWeight ?? this.maxWeight,
      goal: goal ?? this.goal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

