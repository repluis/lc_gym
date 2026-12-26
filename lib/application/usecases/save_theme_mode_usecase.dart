import '../../domain/repositories/app_setting_repository.dart';
import '../../domain/value_objects/app_theme_mode.dart';

class SaveThemeModeUseCase {
  final AppSettingRepository _repository;

  SaveThemeModeUseCase(this._repository);

  Future<void> execute(AppThemeMode mode) async {
    await _repository.setValue(AppThemeMode.settingKey, mode.name);
  }
}
