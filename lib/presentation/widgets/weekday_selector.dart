import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../utils/date_formats.dart';

/// Fila L M M J V S D. Con [multiple] = false funciona como selección única.
/// Los días van de 1 (lunes) a 7 (domingo).
class WeekdaySelector extends StatelessWidget {
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;
  final bool multiple;

  /// Día marcado con borde (normalmente hoy).
  final int? highlightDay;

  const WeekdaySelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.multiple = true,
    this.highlightDay,
  });

  static const List<String> _letters = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  void _toggle(int day) {
    if (!multiple) {
      onChanged({day});
      return;
    }
    final next = Set<int>.of(selected);
    next.contains(day) ? next.remove(day) : next.add(day);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var day = 1; day <= 7; day++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
              child: Semantics(
                button: true,
                selected: selected.contains(day),
                label: DateFormats.weekdayName(day),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => _toggle(day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected.contains(day) ? colors.accent : colors.surfaceAlt,
                      border: Border.all(
                        color: day == highlightDay ? colors.accent : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      _letters[day - 1],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selected.contains(day) ? colors.onAccent : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
