import 'package:flutter/material.dart';
import '../../application/usecases/get_theme_mode_usecase.dart';
import '../../application/usecases/save_theme_mode_usecase.dart';
import '../../domain/value_objects/app_theme_mode.dart';

/// Mantiene el modo de apariencia (claro / oscuro / sistema) y avisa a la app
/// cuando cambia, para que `MaterialApp` se reconstruya.
class ThemeController extends ChangeNotifier {
  final GetThemeModeUseCase _getThemeMode;
  final SaveThemeModeUseCase _saveThemeMode;

  ThemeController(this._getThemeMode, this._saveThemeMode);

  AppThemeMode _mode = AppThemeMode.system;

  AppThemeMode get mode => _mode;

  ThemeMode get materialMode => switch (_mode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };

  Future<void> load() async {
    _mode = await _getThemeMode.execute();
    notifyListeners();
  }

  Future<void> setMode(AppThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _saveThemeMode.execute(mode);
  }
}
