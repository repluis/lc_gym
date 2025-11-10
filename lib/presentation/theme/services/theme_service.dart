import 'package:flutter/material.dart';
import '../../../application/usecases/get_theme_config_usecase.dart';

class ThemeService {
  final GetThemeConfigUseCase _getThemeConfigUseCase;

  ThemeService(this._getThemeConfigUseCase);

  /// Obtiene el ThemeData basado en la configuración guardada
  Future<ThemeData> getThemeData() async {
    final themeConfig = await _getThemeConfigUseCase.execute();
    
    if (themeConfig == null) {
      // Tema por defecto si no hay configuración
      return ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black87),
        useMaterial3: true,
      );
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: Color(themeConfig.primaryColor),
        onPrimary: Colors.white,
        secondary: Color(themeConfig.secondaryColor),
        onSecondary: Colors.white,
        error: Color(themeConfig.errorColor),
        onError: Colors.white,
        surface: Color(themeConfig.surfaceColor),
        onSurface: Color(themeConfig.textColor),
        background: Color(themeConfig.backgroundColor),
        onBackground: Color(themeConfig.textColor),
      ),
      scaffoldBackgroundColor: Color(themeConfig.backgroundColor),
      cardColor: Color(themeConfig.surfaceColor),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: Color(themeConfig.textColor)),
        bodyMedium: TextStyle(color: Color(themeConfig.textColor)),
        bodySmall: TextStyle(color: Color(themeConfig.textColor)),
        titleLarge: TextStyle(color: Color(themeConfig.textColor)),
        titleMedium: TextStyle(color: Color(themeConfig.textColor)),
        titleSmall: TextStyle(color: Color(themeConfig.textColor)),
      ),
      iconTheme: IconThemeData(color: Color(themeConfig.iconColor)),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(themeConfig.buttonColor),
          foregroundColor: Colors.white,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Color(themeConfig.buttonColor),
        foregroundColor: Colors.white,
      ),
    );
  }

  /// Convierte un Color a int (ARGB)
  static int colorToInt(Color color) {
    return color.value;
  }

  /// Convierte un int (ARGB) a Color
  static Color intToColor(int value) {
    return Color(value);
  }
}

