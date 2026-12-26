import 'package:flutter/material.dart';
import '../../../application/usecases/update_exercise_usecase.dart';
import '../../../domain/entities/exercise.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/app_snackbar.dart';

/// Edita nombre y meta de un ejercicio. Devuelve `true` al guardar.
class EditExerciseScreen extends StatefulWidget {
  final Exercise exercise;
  final UpdateExerciseUseCase updateExerciseUseCase;

  const EditExerciseScreen({
    super.key,
    required this.exercise,
    required this.updateExerciseUseCase,
  });

  @override
  State<EditExerciseScreen> createState() => _EditExerciseScreenState();
}

class _EditExerciseScreenState extends State<EditExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.exercise.name);
  late final _goalController =
      TextEditingController(text: widget.exercise.goal?.toString() ?? '');
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  double? _parse(String text) => double.tryParse(text.replaceAll(',', '.'));

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final goalText = _goalController.text.trim();
      final e = widget.exercise;
      // Se construye completo porque copyWith no permite borrar la meta (null).
      final updated = Exercise(
        id: e.id,
        name: _nameController.text.trim(),
        minRepetitions: e.minRepetitions,
        maxRepetitions: e.maxRepetitions,
        initialWeight: e.initialWeight,
        maxWeight: e.maxWeight,
        goal: goalText.isEmpty ? null : _parse(goalText),
        status: e.status,
        createdAt: e.createdAt,
        updatedAt: DateTime.now(),
      );

      final success = await widget.updateExerciseUseCase.execute(updated);
      if (!mounted) return;
      if (success) {
        AppSnackBar.success(context, 'Ejercicio actualizado');
        Navigator.of(context).pop(true);
      } else {
        AppSnackBar.error(context, 'No se pudo actualizar el ejercicio');
      }
    } catch (e) {
      debugPrint('Error al actualizar ejercicio: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo actualizar el ejercicio');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar ejercicio')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del ejercicio',
                    prefixIcon: Icon(Icons.fitness_center),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'El nombre es requerido'
                      : null,
                ),
                const SizedBox(height: AppSpacing.l),
                TextFormField(
                  controller: _goalController,
                  decoration: const InputDecoration(
                    labelText: 'Meta de peso (kg)',
                    hintText: 'Ej: 50',
                    prefixIcon: Icon(Icons.flag_outlined),
                    helperText: 'Opcional. Déjalo vacío para quitar la meta.',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final goal = _parse(value);
                    return goal == null || goal <= 0 ? 'Ingresa un peso mayor a 0' : null;
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: _isLoading ? null : _handleUpdate,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar cambios'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
