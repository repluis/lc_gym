class Log {
  final String id;
  final String userName;
  final String type; // error, exito, informativo, otros
  final String description;
  final String fileName;
  final String function;
  final DateTime createdAt;
  final DateTime updatedAt;

  Log({
    required this.id,
    required this.userName,
    required this.type,
    required this.description,
    required this.fileName,
    required this.function,
    required this.createdAt,
    required this.updatedAt,
  });

  Log copyWith({
    String? id,
    String? userName,
    String? type,
    String? description,
    String? fileName,
    String? function,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Log(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      type: type ?? this.type,
      description: description ?? this.description,
      fileName: fileName ?? this.fileName,
      function: function ?? this.function,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

