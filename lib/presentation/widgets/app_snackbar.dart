import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// SnackBars con el estilo de la app: fondo neutro + ícono del color del
/// estado (ARQUITECTURA.md §6.2, regla 8). Nunca se pinta el SnackBar entero.
abstract final class AppSnackBar {
  static void success(BuildContext context, String message) =>
      _show(context, message, Icons.check_circle_outline, context.colors.success);

  static void error(BuildContext context, String message) =>
      _show(context, message, Icons.error_outline, context.colors.error);

  static void warning(BuildContext context, String message) =>
      _show(context, message, Icons.warning_amber_outlined, context.colors.warning);

  static void info(BuildContext context, String message) =>
      _show(context, message, Icons.info_outline, context.colors.accent);

  static void _show(
    BuildContext context,
    String message,
    IconData icon,
    Color iconColor,
  ) {
    // En el SnackBar (fondo oscuro en tema claro) el ícono necesita la
    // variante clara del color de estado para tener contraste.
    final isLight = Theme.of(context).brightness == Brightness.light;
    final color = isLight
        ? Color.lerp(iconColor, context.colors.background, 0.45)!
        : iconColor;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: AppSpacing.m),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}
