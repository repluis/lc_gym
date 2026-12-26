import 'package:flutter/material.dart';

/// Campo con aspecto de input que abre un selector al tocarlo.
class PickerField extends StatelessWidget {
  final String label;
  final String? value;
  final String? hint;
  final String? helper;
  final String? errorText;
  final IconData icon;
  final VoidCallback onTap;

  /// Si se pasa, muestra una ✕ para vaciar el valor.
  final VoidCallback? onClear;

  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.hint,
    this.helper,
    this.errorText,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        isEmpty: !hasValue,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helper,
          errorText: errorText,
          prefixIcon: Icon(icon),
          suffixIcon: hasValue && onClear != null
              ? IconButton(icon: const Icon(Icons.close), tooltip: 'Quitar', onPressed: onClear)
              : const Icon(Icons.arrow_drop_down),
        ),
        child: hasValue ? Text(value!, style: Theme.of(context).textTheme.bodyLarge) : null,
      ),
    );
  }
}
