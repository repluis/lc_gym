import '../../domain/repositories/app_setting_repository.dart';
import '../../domain/value_objects/app_theme_mode.dart';

class GetThemeModeUseCase {
  final AppSettingRepository _repository;

  GetThemeModeUseCase(this._repository);

  /// Modo de apariencia guardado; por defecto sigue al sistema.
  Future<AppThemeMode> execute() async {
    final value = await _repository.getValue(AppThemeMode.settingKey);
    return AppThemeMode.fromStorage(value);
  }
}
