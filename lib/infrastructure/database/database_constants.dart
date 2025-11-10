/// Constantes para nombres de tablas y columnas de la base de datos
/// Facilita el cambio de base de datos al centralizar los nombres
class DatabaseConstants {
  // Nombres de tablas
  static const String tableUser = 'usuario';
  static const String tableExercise = 'exercise';
  static const String tableUserExercise = 'user_exercise';
  static const String tableRestTime = 'rest_time';
  static const String tableExerciseSchedule = 'exercise_schedule';

  // Nombres de columnas comunes (presentes en todas las tablas)
  static const String columnId = 'id';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  // Columnas de tabla usuario
  static const String columnFirstName = 'first_name';
  static const String columnLastName = 'last_name';
  static const String columnEmail = 'email';
  static const String columnPassword = 'password';
  static const String columnPhone = 'phone';
  static const String columnAddress = 'address';
  static const String columnStatus = 'status';

  // Columnas de tabla exercise
  static const String columnName = 'name';
  static const String columnMinRepetitions = 'min_repetitions';
  static const String columnMaxRepetitions = 'max_repetitions';
  static const String columnInitialWeight = 'initial_weight';
  static const String columnMaxWeight = 'max_weight';
  static const String columnGoal = 'goal';

  // Columnas de tabla user_exercise
  static const String columnUserId = 'user_id';
  static const String columnExerciseId = 'exercise_id';
  static const String columnDate = 'date';
  static const String columnTime = 'time';
  static const String columnWeight = 'weight';
  static const String columnRepetitions = 'repetitions';

  // Columnas de tabla rest_time
  static const String columnHours = 'hours';
  static const String columnMinutes = 'minutes';
  static const String columnSeconds = 'seconds';

  // Columnas de tabla exercise_schedule
  static const String columnDayOfWeek = 'day_of_week';
}

