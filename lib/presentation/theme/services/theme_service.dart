import 'package:flutter/material.dart';
import '../../../application/usecases/get_theme_config_usecase.dart';
import '../models/app_theme.dart';

class ThemeService {
  final GetThemeConfigUseCase _getThemeConfigUseCase;

  ThemeService(this._getThemeConfigUseCase);

  /// Paleta de colores profesional para modo claro
  static ColorScheme get _lightColorScheme {
    return const ColorScheme.light(
      // Color primario: Azul profesional vibrante
      primary: Color(0xFF2196F3), // Blue 500
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFBBDEFB), // Blue 100
      onPrimaryContainer: Color(0xFF0D47A1), // Blue 900
      
      // Color secundario: Verde profesional
      secondary: Color(0xFF4CAF50), // Green 500
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFC8E6C9), // Green 100
      onSecondaryContainer: Color(0xFF1B5E20), // Green 900
      
      // Color terciario: Naranja para acentos
      tertiary: Color(0xFFFF9800), // Orange 500
      onTertiary: Color(0xFFFFFFFF),
      
      // Errores
      error: Color(0xFFD32F2F), // Red 700
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFCDD2), // Red 100
      onErrorContainer: Color(0xFFB71C1C), // Red 900
      
      // Superficies
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF212121), // Grey 900
      surfaceVariant: Color(0xFFF5F5F5), // Grey 100
      onSurfaceVariant: Color(0xFF616161), // Grey 700
      
      // Fondo
      background: Color(0xFFFAFAFA), // Grey 50
      onBackground: Color(0xFF212121), // Grey 900
      
      // Outline
      outline: Color(0xFFBDBDBD), // Grey 400
      outlineVariant: Color(0xFFE0E0E0), // Grey 300
      
      // Shadow
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      
      // Inverse
      inverseSurface: Color(0xFF121212),
      onInverseSurface: Color(0xFFFAFAFA),
      inversePrimary: Color(0xFF64B5F6), // Blue 300
    );
  }

  /// Paleta de colores profesional para modo oscuro
  static ColorScheme get _darkColorScheme {
    return const ColorScheme.dark(
      // Color primario: Azul más suave para modo oscuro
      primary: Color(0xFF64B5F6), // Blue 300
      onPrimary: Color(0xFF0D47A1), // Blue 900
      primaryContainer: Color(0xFF1565C0), // Blue 800
      onPrimaryContainer: Color(0xFFBBDEFB), // Blue 100
      
      // Color secundario: Verde más suave
      secondary: Color(0xFF81C784), // Green 300
      onSecondary: Color(0xFF1B5E20), // Green 900
      secondaryContainer: Color(0xFF2E7D32), // Green 800
      onSecondaryContainer: Color(0xFFC8E6C9), // Green 100
      
      // Color terciario: Naranja más suave
      tertiary: Color(0xFFFFB74D), // Orange 300
      onTertiary: Color(0xFFE65100), // Orange 900
      
      // Errores
      error: Color(0xFFEF5350), // Red 400
      onError: Color(0xFFB71C1C), // Red 900
      errorContainer: Color(0xFFC62828), // Red 800
      onErrorContainer: Color(0xFFFFCDD2), // Red 100
      
      // Superficies
      surface: Color(0xFF1E1E1E), // Casi negro con toque gris
      onSurface: Color(0xFFE0E0E0), // Grey 300
      surfaceVariant: Color(0xFF2C2C2C), // Gris oscuro
      onSurfaceVariant: Color(0xFFBDBDBD), // Grey 400
      
      // Fondo
      background: Color(0xFF121212), // Material Dark background
      onBackground: Color(0xFFE0E0E0), // Grey 300
      
      // Outline
      outline: Color(0xFF616161), // Grey 700
      outlineVariant: Color(0xFF424242), // Grey 800
      
      // Shadow
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      
      // Inverse
      inverseSurface: Color(0xFFFAFAFA),
      onInverseSurface: Color(0xFF121212),
      inversePrimary: Color(0xFF2196F3), // Blue 500
    );
  }

  /// Obtiene el ThemeData basado en la configuración guardada y el modo del sistema
  Future<ThemeData> getThemeData([Brightness? systemBrightness]) async {
    // Detectar el modo del sistema si no se proporciona
    final brightness = systemBrightness ?? 
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    
    final isDarkMode = brightness == Brightness.dark;
    
    final themeConfig = await _getThemeConfigUseCase.execute();
    
    // Si hay configuración guardada con un tema predefinido, usarlo
    if (themeConfig != null && themeConfig.themeName != null) {
      final themeName = AppTheme.getThemeNameFromString(themeConfig.themeName);
      if (themeName != null) {
        final appTheme = AppTheme.getThemeByName(themeName);
        final colorScheme = isDarkMode ? appTheme.darkScheme : appTheme.lightScheme;
        
        return ThemeData(
          useMaterial3: true,
          colorScheme: colorScheme,
          scaffoldBackgroundColor: colorScheme.background,
          cardColor: colorScheme.surface,
          textTheme: TextTheme(
            bodyLarge: TextStyle(
              color: colorScheme.onSurface,
            ),
            bodyMedium: TextStyle(
              color: colorScheme.onSurface,
            ),
            bodySmall: TextStyle(
              color: colorScheme.onSurfaceVariant,
            ),
            titleLarge: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
            titleMedium: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            titleSmall: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          iconTheme: IconThemeData(
            color: colorScheme.onSurface,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              elevation: 2,
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: colorScheme.surface,
            foregroundColor: colorScheme.onSurface,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            color: colorScheme.surface,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
    
    // Si hay configuración guardada sin tema predefinido, usar colores personalizados
    if (themeConfig != null) {
      return ThemeData(
        useMaterial3: true,
        colorScheme: isDarkMode ? _darkColorScheme : _lightColorScheme,
        scaffoldBackgroundColor: isDarkMode 
            ? _darkColorScheme.background 
            : _lightColorScheme.background,
        cardColor: isDarkMode 
            ? _darkColorScheme.surface 
            : _lightColorScheme.surface,
        textTheme: TextTheme(
          bodyLarge: TextStyle(
            color: isDarkMode 
                ? _darkColorScheme.onSurface 
                : _lightColorScheme.onSurface,
          ),
          bodyMedium: TextStyle(
            color: isDarkMode 
                ? _darkColorScheme.onSurface 
                : _lightColorScheme.onSurface,
          ),
          bodySmall: TextStyle(
            color: isDarkMode 
                ? _darkColorScheme.onSurfaceVariant 
                : _lightColorScheme.onSurfaceVariant,
          ),
          titleLarge: TextStyle(
            color: isDarkMode 
                ? _darkColorScheme.onSurface 
                : _lightColorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: TextStyle(
            color: isDarkMode 
                ? _darkColorScheme.onSurface 
                : _lightColorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            color: isDarkMode 
                ? _darkColorScheme.onSurface 
                : _lightColorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        iconTheme: IconThemeData(
          color: isDarkMode 
              ? _darkColorScheme.onSurface 
              : _lightColorScheme.onSurface,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: isDarkMode 
                ? _darkColorScheme.primary 
                : _lightColorScheme.primary,
            foregroundColor: isDarkMode 
                ? _darkColorScheme.onPrimary 
                : _lightColorScheme.onPrimary,
            elevation: 2,
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: isDarkMode 
              ? _darkColorScheme.primary 
              : _lightColorScheme.primary,
          foregroundColor: isDarkMode 
              ? _darkColorScheme.onPrimary 
              : _lightColorScheme.onPrimary,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: isDarkMode 
              ? _darkColorScheme.surface 
              : _lightColorScheme.surface,
          foregroundColor: isDarkMode 
              ? _darkColorScheme.onSurface 
              : _lightColorScheme.onSurface,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: isDarkMode 
              ? _darkColorScheme.surface 
              : _lightColorScheme.surface,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }

    // Tema por defecto basado en el modo del sistema
    return ThemeData(
      useMaterial3: true,
      colorScheme: isDarkMode ? _darkColorScheme : _lightColorScheme,
      scaffoldBackgroundColor: isDarkMode 
          ? _darkColorScheme.background 
          : _lightColorScheme.background,
      cardColor: isDarkMode 
          ? _darkColorScheme.surface 
          : _lightColorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: isDarkMode 
            ? _darkColorScheme.surface 
            : _lightColorScheme.surface,
        foregroundColor: isDarkMode 
            ? _darkColorScheme.onSurface 
            : _lightColorScheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: isDarkMode 
            ? _darkColorScheme.surface 
            : _lightColorScheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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

