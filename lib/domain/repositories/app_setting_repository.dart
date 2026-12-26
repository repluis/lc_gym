/// Preferencias de la app en formato clave/valor (tabla app_setting).
abstract class AppSettingRepository {
  /// Valor guardado para [key], o null si no existe.
  Future<String?> getValue(String key);

  /// Crea o actualiza el valor de [key].
  Future<void> setValue(String key, String value);
}
