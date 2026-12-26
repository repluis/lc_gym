import 'package:flutter/material.dart';

/// Paleta oficial de LC Gym: "niebla y tinta".
///
/// Blancos con un toque azulado y negros azulados (nunca #FFFFFF ni #000000
/// puros) para que la app sea cómoda a la vista, con un solo color de acento
/// (azul acero) y colores de estado apagados.
///
/// Es la ÚNICA fuente de colores de la app. Ningún widget debe usar
/// `Colors.xxx` ni `Color(0x...)` directamente: los colores se leen del
/// `Theme` (que se construye a partir de esta clase) o de [AppColors].
/// Reglas completas en `docs/ARQUITECTURA.md` §6.
///
/// Todos los pares texto/fondo cumplen contraste WCAG AA (≥ 4.5:1), salvo
/// [AppColorTokens.textMuted], que es solo para texto deshabilitado o pistas.
abstract final class AppColors {
  /// Tema claro (por defecto).
  static const AppColorTokens light = AppColorTokens(
    // Fondos y superficies
    background: Color(0xFFF3F5F8), // blanco niebla azulado
    surface: Color(0xFFFBFCFD), // tarjetas, hojas inferiores
    surfaceAlt: Color(0xFFE9EDF2), // campos de texto, chips, filas alternas
    border: Color(0xFFD5DCE5), // bordes de tarjetas y campos
    divider: Color(0xFFE3E8EE),
    scrim: Color(0x661A2230), // velo detrás de diálogos

    // Texto
    textPrimary: Color(0xFF1A2230), // negro azulado — 14:1 sobre background
    textSecondary: Color(0xFF556070), // subtítulos, etiquetas — 6:1
    textMuted: Color(0xFF8A94A3), // deshabilitado, placeholders (no usar para info)

    // Marca
    primary: Color(0xFF1E2A3D), // tinta: AppBar, botón principal, NavigationBar seleccionada
    onPrimary: Color(0xFFF3F5F8),
    accent: Color(0xFF44679A), // azul acero: enlaces, foco, días de gym, gráfica principal
    onAccent: Color(0xFFFBFCFD),
    accentSoft: Color(0xFFDDE6F2), // fondo de chips seleccionados, resaltados suaves

    // Estados (apagados, no fluorescentes)
    success: Color(0xFF357A5C), // verde salvia — serie guardada, récord
    successSoft: Color(0xFFDCEEE5),
    warning: Color(0xFF96671E), // ámbar tostado — validaciones, meta
    warningSoft: Color(0xFFF4E9D5),
    error: Color(0xFFB4473F), // ladrillo — eliminar, errores
    errorSoft: Color(0xFFF5DEDB),
    onStatus: Color(0xFFFBFCFD), // texto sobre success / warning / error sólidos

    // Calendario de asistencia: nivel 0 = no fue, 1–4 = volumen del día
    heatmap: [
      Color(0xFFE9EDF2),
      Color(0xFFC8D5E8),
      Color(0xFF94ADD2),
      Color(0xFF5F83B8),
      Color(0xFF34557F),
    ],

    // Series de gráficas (en este orden). Distinguibles entre sí y apagadas.
    chart: [
      Color(0xFF4F74A8), // 0 azul acero  — serie principal
      Color(0xFF4A9474), // 1 salvia
      Color(0xFFC08A35), // 2 ámbar
      Color(0xFF8571AD), // 3 lavanda
      Color(0xFFB95A52), // 4 ladrillo
      Color(0xFF3F8E9B), // 5 verde azulado
    ],
    chartGrid: Color(0xFFE3E8EE), // líneas de cuadrícula
    chartAxis: Color(0xFF8A94A3), // etiquetas de ejes
    chartGoal: Color(0xFF96671E), // línea punteada de meta
  );

  /// Tema oscuro: negro azulado profundo, sin negro puro.
  static const AppColorTokens dark = AppColorTokens(
    background: Color(0xFF0E131B),
    surface: Color(0xFF151C27),
    surfaceAlt: Color(0xFF1C2533),
    border: Color(0xFF2A3445),
    divider: Color(0xFF222C3A),
    scrim: Color(0x99070A0F),

    textPrimary: Color(0xFFE4E8EE),
    textSecondary: Color(0xFFA0AAB8),
    textMuted: Color(0xFF6B7686),

    primary: Color(0xFFC9D5E6), // en oscuro la "tinta" se invierte a niebla
    onPrimary: Color(0xFF0E131B),
    accent: Color(0xFF7FA0CF),
    onAccent: Color(0xFF0E131B),
    accentSoft: Color(0xFF233752),

    success: Color(0xFF6DBF98),
    successSoft: Color(0xFF1C3329),
    warning: Color(0xFFD9A752),
    warningSoft: Color(0xFF3A2E1A),
    error: Color(0xFFE07A72),
    errorSoft: Color(0xFF3D2221),
    onStatus: Color(0xFF0E131B),

    heatmap: [
      Color(0xFF1C2533),
      Color(0xFF233752),
      Color(0xFF33507A),
      Color(0xFF4D70A3),
      Color(0xFF7FA0CF),
    ],

    chart: [
      Color(0xFF7FA0CF),
      Color(0xFF6DBF98),
      Color(0xFFD9A752),
      Color(0xFFA994D1),
      Color(0xFFE07A72),
      Color(0xFF6CB7C3),
    ],
    chartGrid: Color(0xFF222C3A),
    chartAxis: Color(0xFF6B7686),
    chartGoal: Color(0xFFD9A752),
  );

  /// Imagen para compartir del calendario: siempre usa la paleta clara,
  /// porque se ve bien sobre cualquier fondo de chat o red social.
  static const AppColorTokens share = light;

  /// Colores de acento alternativos que el usuario podría elegir en el futuro
  /// (Configuración → Apariencia). Todos con contraste AA sobre `light.surface`.
  static const List<Color> accentOptions = [
    Color(0xFF44679A), // azul acero (por defecto)
    Color(0xFF357A5C), // salvia
    Color(0xFF6A5A9C), // lavanda
    Color(0xFF2F7682), // verde azulado
    Color(0xFF8A5A3C), // cobre
  ];

  /// Devuelve el nivel 0–4 del calendario según el volumen del día
  /// relativo al día de mayor volumen del periodo mostrado.
  static int heatmapLevel(double dayVolume, double maxVolume) {
    if (dayVolume <= 0 || maxVolume <= 0) return 0;
    final ratio = dayVolume / maxVolume;
    if (ratio <= 0.25) return 1;
    if (ratio <= 0.50) return 2;
    if (ratio <= 0.75) return 3;
    return 4;
  }
}

/// Conjunto de colores de un tema. Ver [AppColors.light] y [AppColors.dark].
@immutable
class AppColorTokens {
  const AppColorTokens({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.divider,
    required this.scrim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorSoft,
    required this.onStatus,
    required this.heatmap,
    required this.chart,
    required this.chartGrid,
    required this.chartAxis,
    required this.chartGoal,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color divider;
  final Color scrim;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;

  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorSoft;
  final Color onStatus;

  /// 5 niveles: índice 0 = sin asistencia, 4 = día de mayor volumen.
  final List<Color> heatmap;

  /// Colores de series para gráficas, en orden de uso.
  final List<Color> chart;
  final Color chartGrid;
  final Color chartAxis;
  final Color chartGoal;

  /// Color de la serie [index] de una gráfica (se repite si hay más series).
  Color chartAt(int index) => chart[index % chart.length];
}
