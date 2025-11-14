/// Configuración de colores del tema de la aplicación
class ThemeConfig {
  final String id;
  final String? themeName; // Nombre del tema predefinido (opcional)
  final int primaryColor; // Color primario (ARGB)
  final int secondaryColor; // Color secundario (ARGB)
  final int buttonColor; // Color de botones (ARGB)
  final int textColor; // Color de texto (ARGB)
  final int iconColor; // Color de iconos (ARGB)
  final int backgroundColor; // Color de fondo (ARGB)
  final int surfaceColor; // Color de superficie (ARGB)
  final int errorColor; // Color de error (ARGB)
  final DateTime createdAt;
  final DateTime updatedAt;

  ThemeConfig({
    required this.id,
    this.themeName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.buttonColor,
    required this.textColor,
    required this.iconColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.errorColor,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convierte un valor int (ARGB) a Color de Flutter
  static int colorToInt(int r, int g, int b, {int a = 255}) {
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  /// Convierte un Color de Flutter a int (ARGB)
  static int colorFromInt(int color) {
    return color;
  }

  ThemeConfig copyWith({
    String? id,
    String? themeName,
    int? primaryColor,
    int? secondaryColor,
    int? buttonColor,
    int? textColor,
    int? iconColor,
    int? backgroundColor,
    int? surfaceColor,
    int? errorColor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ThemeConfig(
      id: id ?? this.id,
      themeName: themeName ?? this.themeName,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      buttonColor: buttonColor ?? this.buttonColor,
      textColor: textColor ?? this.textColor,
      iconColor: iconColor ?? this.iconColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      errorColor: errorColor ?? this.errorColor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

