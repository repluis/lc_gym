import '../../application/usecases/create_log_usecase.dart';

enum LogType {
  error,
  success,
  info,
  other,
}

class LoggingService {
  static LoggingService? _instance;
  CreateLogUseCase? _createLogUseCase;

  LoggingService._();

  static LoggingService get instance {
    _instance ??= LoggingService._();
    return _instance!;
  }

  void initialize(CreateLogUseCase createLogUseCase) {
    _createLogUseCase = createLogUseCase;
  }

  /// Crea un log de forma asíncrona sin bloquear la ejecución
  Future<void> log({
    required String userName,
    required LogType type,
    required String description,
    String? fileName,
    String? function,
  }) async {
    if (_createLogUseCase == null) {
      // Si el servicio no está inicializado, no hacemos nada
      return;
    }

    try {
      // Obtener el nombre del archivo automáticamente si no se proporciona
      final String finalFileName = fileName ?? _getCurrentFileName();
      final String finalFunction = function ?? _getCurrentFunction();

      await _createLogUseCase!.execute(
        userName: userName,
        type: _logTypeToString(type),
        description: description,
        fileName: finalFileName,
        function: finalFunction,
      );
    } catch (e) {
      // Si falla el logging, no queremos que afecte la aplicación
      // Solo imprimimos en consola como fallback
      print('Error al crear log: $e');
    }
  }

  /// Método helper para obtener el nombre del archivo actual
  String _getCurrentFileName() {
    try {
      final stackTrace = StackTrace.current;
      final frames = stackTrace.toString().split('\n');
      if (frames.length > 2) {
        // Buscar el frame que contiene el archivo .dart
        for (final frame in frames) {
          final match = RegExp(r'\(([^)]+\.dart)').firstMatch(frame);
          if (match != null) {
            final filePath = match.group(1)!;
            return filePath.split('/').last.split('\\').last;
          }
        }
      }
    } catch (e) {
      // Si falla, retornar un valor por defecto
    }
    return 'unknown.dart';
  }

  /// Método helper para obtener el nombre de la función actual
  String _getCurrentFunction() {
    try {
      final stackTrace = StackTrace.current;
      final frames = stackTrace.toString().split('\n');
      if (frames.length > 2) {
        // Buscar el frame que contiene el nombre de la función
        for (final frame in frames) {
          final match = RegExp(r'(\w+)\s*\(').firstMatch(frame);
          if (match != null) {
            return match.group(1)!;
          }
        }
      }
    } catch (e) {
      // Si falla, retornar un valor por defecto
    }
    return 'unknown';
  }

  String _logTypeToString(LogType type) {
    switch (type) {
      case LogType.error:
        return 'error';
      case LogType.success:
        return 'success';
      case LogType.info:
        return 'info';
      case LogType.other:
        return 'other';
    }
  }

  /// Métodos de conveniencia para cada tipo de log
  Future<void> logError({
    required String userName,
    required String description,
    String? fileName,
    String? function,
  }) async {
    await log(
      userName: userName,
      type: LogType.error,
      description: description,
      fileName: fileName,
      function: function,
    );
  }

  Future<void> logSuccess({
    required String userName,
    required String description,
    String? fileName,
    String? function,
  }) async {
    await log(
      userName: userName,
      type: LogType.success,
      description: description,
      fileName: fileName,
      function: function,
    );
  }

  Future<void> logInfo({
    required String userName,
    required String description,
    String? fileName,
    String? function,
  }) async {
    await log(
      userName: userName,
      type: LogType.info,
      description: description,
      fileName: fileName,
      function: function,
    );
  }

  Future<void> logOther({
    required String userName,
    required String description,
    String? fileName,
    String? function,
  }) async {
    await log(
      userName: userName,
      type: LogType.other,
      description: description,
      fileName: fileName,
      function: function,
    );
  }
}

