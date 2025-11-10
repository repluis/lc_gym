import 'package:uuid/uuid.dart';
import '../../domain/entities/theme_config.dart';
import '../../domain/repositories/theme_config_repository.dart';

class SaveThemeConfigUseCase {
  final ThemeConfigRepository _repository;
  final Uuid _uuid = const Uuid();

  SaveThemeConfigUseCase(this._repository);

  Future<String> execute({
    required int primaryColor,
    required int secondaryColor,
    required int buttonColor,
    required int textColor,
    required int iconColor,
    required int backgroundColor,
    required int surfaceColor,
    required int errorColor,
  }) async {
    final now = DateTime.now();
    
    // Obtener configuración existente o crear nueva
    final existing = await _repository.getThemeConfig();
    
    final themeConfig = existing != null
        ? existing.copyWith(
            primaryColor: primaryColor,
            secondaryColor: secondaryColor,
            buttonColor: buttonColor,
            textColor: textColor,
            iconColor: iconColor,
            backgroundColor: backgroundColor,
            surfaceColor: surfaceColor,
            errorColor: errorColor,
            updatedAt: now,
          )
        : ThemeConfig(
            id: _uuid.v4(),
            primaryColor: primaryColor,
            secondaryColor: secondaryColor,
            buttonColor: buttonColor,
            textColor: textColor,
            iconColor: iconColor,
            backgroundColor: backgroundColor,
            surfaceColor: surfaceColor,
            errorColor: errorColor,
            createdAt: now,
            updatedAt: now,
          );

    return await _repository.saveThemeConfig(themeConfig);
  }
}

