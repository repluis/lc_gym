import 'package:uuid/uuid.dart';
import '../../domain/entities/theme_config.dart';
import '../../domain/repositories/theme_config_repository.dart';
import '../../presentation/theme/models/app_theme.dart';

class SaveThemeByNameUseCase {
  final ThemeConfigRepository _repository;
  final Uuid _uuid = const Uuid();

  SaveThemeByNameUseCase(this._repository);

  Future<String> execute({required AppThemeName themeName}) async {
    final now = DateTime.now();
    
    // Obtener el tema predefinido
    final appTheme = AppTheme.getThemeByName(themeName);
    
    // Obtener configuración existente o crear nueva
    final existing = await _repository.getThemeConfig();
    
    // Convertir colores del tema a int (ARGB)
    final primaryColor = appTheme.lightScheme.primary.value;
    final secondaryColor = appTheme.lightScheme.secondary.value;
    final buttonColor = appTheme.lightScheme.primary.value;
    final textColor = appTheme.lightScheme.onSurface.value;
    final iconColor = appTheme.lightScheme.onSurface.value;
    final backgroundColor = appTheme.lightScheme.background.value;
    final surfaceColor = appTheme.lightScheme.surface.value;
    final errorColor = appTheme.lightScheme.error.value;
    
    final themeConfig = existing != null
        ? existing.copyWith(
            themeName: themeName.toString(),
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
            themeName: themeName.toString(),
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

