/// Modo de apariencia elegido por el usuario.
/// Se guarda en `app_setting` con la clave [AppThemeMode.settingKey].
enum AppThemeMode {
  light,
  dark,
  system;

  static const String settingKey = 'theme_mode';

  /// Convierte el valor guardado; si no se reconoce, usa [AppThemeMode.system].
  static AppThemeMode fromStorage(String? value) {
    return AppThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => AppThemeMode.system,
    );
  }
}
