/// Espaciados y radios permitidos (ARQUITECTURA.md §5).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Margen lateral de las pantallas.
  static const double screen = l;
}

abstract final class AppRadius {
  static const double field = 8; // campos, chips, botones
  static const double card = 12; // tarjetas
  static const double sheet = 20; // hojas inferiores y diálogos
}
