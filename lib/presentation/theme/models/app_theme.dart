import 'package:flutter/material.dart';

enum AppThemeName {
  gymDay,
  gymBeast,
  gymPower,
  gymFlex,
  gymRush,
  gymZen,
  gymFire,
  gymWave,
}

class AppTheme {
  final AppThemeName name;
  final String displayName;
  final String emoji;
  final String description;
  final ColorScheme lightScheme;
  final ColorScheme darkScheme;

  const AppTheme({
    required this.name,
    required this.displayName,
    required this.emoji,
    required this.description,
    required this.lightScheme,
    required this.darkScheme,
  });

  static const List<AppTheme> themes = [
    AppTheme(
      name: AppThemeName.gymDay,
      displayName: 'GymDay',
      emoji: '💪',
      description: 'El clásico día de gimnasio',
      lightScheme: ColorScheme.light(
        primary: Color(0xFF2196F3), // Azul vibrante
        secondary: Color(0xFF4CAF50), // Verde
        tertiary: Color(0xFFFF9800), // Naranja
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFFAFAFA),
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFF64B5F6), // Azul suave
        secondary: Color(0xFF81C784), // Verde suave
        tertiary: Color(0xFFFFB74D), // Naranja suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
      ),
    ),
    AppTheme(
      name: AppThemeName.gymBeast,
      displayName: 'GymBeast',
      emoji: '🦍',
      description: 'Para las bestias del gimnasio',
      lightScheme: ColorScheme.light(
        primary: Color(0xFF9C27B0), // Púrpura intenso
        secondary: Color(0xFFE91E63), // Rosa fuerte
        tertiary: Color(0xFFFF5722), // Naranja rojizo
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFF3E5F5), // Púrpura muy claro
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFFBA68C8), // Púrpura suave
        secondary: Color(0xFFF48FB1), // Rosa suave
        tertiary: Color(0xFFFF8A65), // Naranja suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1A1A1A),
        background: Color(0xFF121212),
      ),
    ),
    AppTheme(
      name: AppThemeName.gymPower,
      displayName: 'GymPower',
      emoji: '⚡',
      description: 'Energía y poder puro',
      lightScheme: ColorScheme.light(
        primary: Color(0xFFFFC107), // Amarillo dorado
        secondary: Color(0xFFFF5722), // Naranja rojizo
        tertiary: Color(0xFFE91E63), // Rosa
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFFFF8E1), // Amarillo muy claro
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFFFFD54F), // Amarillo suave
        secondary: Color(0xFFFF8A65), // Naranja suave
        tertiary: Color(0xFFF48FB1), // Rosa suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
      ),
    ),
    AppTheme(
      name: AppThemeName.gymFlex,
      displayName: 'GymFlex',
      emoji: '💎',
      description: 'Estilo y elegancia',
      lightScheme: ColorScheme.light(
        primary: Color(0xFF00BCD4), // Cian
        secondary: Color(0xFF009688), // Verde azulado
        tertiary: Color(0xFF3F51B5), // Índigo
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFE0F7FA), // Cian muy claro
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFF4DD0E1), // Cian suave
        secondary: Color(0xFF4DB6AC), // Verde azulado suave
        tertiary: Color(0xFF7986CB), // Índigo suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
      ),
    ),
    AppTheme(
      name: AppThemeName.gymRush,
      displayName: 'GymRush',
      emoji: '🔥',
      description: 'Rápido y furioso',
      lightScheme: ColorScheme.light(
        primary: Color(0xFFF44336), // Rojo intenso
        secondary: Color(0xFFFF9800), // Naranja
        tertiary: Color(0xFFFFEB3B), // Amarillo
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFFFEBEE), // Rojo muy claro
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFFE57373), // Rojo suave
        secondary: Color(0xFFFFB74D), // Naranja suave
        tertiary: Color(0xFFFFF176), // Amarillo suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
      ),
    ),
    AppTheme(
      name: AppThemeName.gymZen,
      displayName: 'GymZen',
      emoji: '🧘',
      description: 'Calma y equilibrio',
      lightScheme: ColorScheme.light(
        primary: Color(0xFF4CAF50), // Verde
        secondary: Color(0xFF8BC34A), // Verde claro
        tertiary: Color(0xFF009688), // Verde azulado
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFE8F5E9), // Verde muy claro
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFF81C784), // Verde suave
        secondary: Color(0xFFAED581), // Verde claro suave
        tertiary: Color(0xFF4DB6AC), // Verde azulado suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
      ),
    ),
    AppTheme(
      name: AppThemeName.gymFire,
      displayName: 'GymFire',
      emoji: '🔥',
      description: 'Intensidad máxima',
      lightScheme: ColorScheme.light(
        primary: Color(0xFFFF6F00), // Naranja intenso
        secondary: Color(0xFFE91E63), // Rosa
        tertiary: Color(0xFF9C27B0), // Púrpura
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFFFF3E0), // Naranja muy claro
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFFFFB74D), // Naranja suave
        secondary: Color(0xFFF48FB1), // Rosa suave
        tertiary: Color(0xFFBA68C8), // Púrpura suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
      ),
    ),
    AppTheme(
      name: AppThemeName.gymWave,
      displayName: 'GymWave',
      emoji: '🌊',
      description: 'Fluido como el agua',
      lightScheme: ColorScheme.light(
        primary: Color(0xFF00ACC1), // Cian azulado
        secondary: Color(0xFF26A69A), // Verde azulado
        tertiary: Color(0xFF42A5F5), // Azul claro
        error: Color(0xFFD32F2F),
        surface: Color(0xFFFFFFFF),
        background: Color(0xFFE0F2F1), // Verde azulado muy claro
      ),
      darkScheme: ColorScheme.dark(
        primary: Color(0xFF4DD0E1), // Cian suave
        secondary: Color(0xFF4DB6AC), // Verde azulado suave
        tertiary: Color(0xFF64B5F6), // Azul suave
        error: Color(0xFFEF5350),
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
      ),
    ),
  ];

  static AppTheme getThemeByName(AppThemeName name) {
    return themes.firstWhere((theme) => theme.name == name);
  }

  static AppThemeName? getThemeNameFromString(String? name) {
    if (name == null) return null;
    try {
      return AppThemeName.values.firstWhere(
        (e) => e.toString() == name,
      );
    } catch (e) {
      return null;
    }
  }
}

