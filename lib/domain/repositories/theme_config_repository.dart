import '../entities/theme_config.dart';

abstract class ThemeConfigRepository {
  /// Obtiene la configuración de tema actual
  /// Retorna null si no existe configuración
  Future<ThemeConfig?> getThemeConfig();

  /// Crea o actualiza la configuración de tema
  Future<String> saveThemeConfig(ThemeConfig themeConfig);

  /// Actualiza la configuración de tema existente
  Future<bool> updateThemeConfig(ThemeConfig themeConfig);
}

