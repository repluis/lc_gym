import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/user_exercise.dart';
import '../../theme/app_spacing.dart';

/// Resultado del formulario de serie.
class SeriesFormResult {
  final double weight;
  final int repetitions;

  const SeriesFormResult({required this.weight, required this.repetitions});
}

/// Pide las repeticiones al terminar una serie. Devuelve null si se cancela.
Future<int?> showRepetitionsDialog(BuildContext context, Exercise exercise) {
  final hint = exercise.minRepetitions != null && exercise.maxRepetitions != null
      ? 'Tu rango: ${exercise.minRepetitions}–${exercise.maxRepetitions}'
      : 'Ej: 10';
  return showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _RepetitionsDialog(hint: hint),
  );
}

/// Edita peso y repeticiones de una serie existente.
Future<SeriesFormResult?> showSeriesFormDialog(
  BuildContext context,
  UserExercise series,
) {
  return showDialog<SeriesFormResult>(
    context: context,
    builder: (_) => _EditSeriesDialog(series: series),
  );
}

class _RepetitionsDialog extends StatefulWidget {
  final String hint;

  const _RepetitionsDialog({required this.hint});

  @override
  State<_RepetitionsDialog> createState() => _RepetitionsDialogState();
}

class _RepetitionsDialogState extends State<_RepetitionsDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reps = int.tryParse(_controller.text);
    if (reps == null || reps <= 0) {
      setState(() => _error = 'Ingresa un número mayor a 0');
      return;
    }
    Navigator.of(context).pop(reps);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('¿Cuántas repeticiones?'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: 'Repeticiones',
          hintText: widget.hint,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Descartar serie'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }
}

class _EditSeriesDialog extends StatefulWidget {
  final UserExercise series;

  const _EditSeriesDialog({required this.series});

  @override
  State<_EditSeriesDialog> createState() => _EditSeriesDialogState();
}

class _EditSeriesDialogState extends State<_EditSeriesDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _weightController =
      TextEditingController(text: widget.series.weight.toString());
  late final _repsController =
      TextEditingController(text: widget.series.repetitions.toString());

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  double? get _weight => double.tryParse(_weightController.text.replaceAll(',', '.'));

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      SeriesFormResult(weight: _weight!, repetitions: int.parse(_repsController.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar serie'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _weightController,
              decoration: const InputDecoration(labelText: 'Peso (kg)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              validator: (_) =>
                  _weight == null || _weight! <= 0 ? 'Ingresa un peso mayor a 0' : null,
            ),
            const SizedBox(height: AppSpacing.l),
            TextFormField(
              controller: _repsController,
              decoration: const InputDecoration(labelText: 'Repeticiones'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                final reps = int.tryParse(value ?? '');
                return reps == null || reps <= 0 ? 'Ingresa un número mayor a 0' : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }
}
