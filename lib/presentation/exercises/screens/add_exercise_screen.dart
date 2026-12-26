import 'package:flutter/material.dart';
import '../../../application/usecases/create_exercise_usecase.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/app_snackbar.dart';

/// Crear ejercicio. (En la Fase 1 se reemplaza por el flujo con catálogo.)
class AddExerciseScreen extends StatefulWidget {
  final CreateExerciseUseCase createExerciseUseCase;

  const AddExerciseScreen({super.key, required this.createExerciseUseCase});

  @override
  State<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _AddExerciseScreenState extends State<AddExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _minRepetitionsController = TextEditingController();
  final _maxRepetitionsController = TextEditingController();
  final _initialWeightController = TextEditingController();
  final _maxWeightController = TextEditingController();
  final _goalController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _minRepetitionsController.dispose();
    _maxRepetitionsController.dispose();
    _initialWeightController.dispose();
    _maxWeightController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());
  double? _double(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await widget.createExerciseUseCase.execute(
        name: _nameController.text.trim(),
        minRepetitions: _int(_minRepetitionsController),
        maxRepetitions: _int(_maxRepetitionsController),
        initialWeight: _double(_initialWeightController),
        maxWeight: _double(_maxWeightController),
        goal: _double(_goalController),
      );
      if (!mounted) return;
      AppSnackBar.success(context, 'Ejercicio creado');
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Error al crear ejercicio: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo crear el ejercicio');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String? _optionalPositiveInt(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final n = int.tryParse(value.trim());
    return n == null || n <= 0 ? 'Ingresa un número mayor a 0' : null;
  }

  String? _optionalPositiveDouble(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final n = double.tryParse(value.trim().replaceAll(',', '.'));
    return n == null || n <= 0 ? 'Ingresa un peso mayor a 0' : null;
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.l);
    const autoHelper = 'Opcional: se llena automáticamente al entrenar';

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo ejercicio')),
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
                    hintText: 'Ej: Press de banca',
                    prefixIcon: Icon(Icons.fitness_center),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'El nombre es requerido'
                      : null,
                ),
                gap,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _minRepetitionsController,
                        decoration: const InputDecoration(
                          labelText: 'Reps mín.',
                          hintText: 'Ej: 8',
                        ),
                        keyboardType: TextInputType.number,
                        validator: _optionalPositiveInt,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: TextFormField(
                        controller: _maxRepetitionsController,
                        decoration: const InputDecoration(
                          labelText: 'Reps máx.',
                          hintText: 'Ej: 12',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final error = _optionalPositiveInt(value);
                          if (error != null) return error;
                          final max = _int(_maxRepetitionsController);
                          final min = _int(_minRepetitionsController);
                          if (max != null && min != null && max < min) {
                            return 'Debe ser ≥ mín.';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                gap,
                TextFormField(
                  controller: _initialWeightController,
                  decoration: const InputDecoration(
                    labelText: 'Peso inicial (kg)',
                    hintText: 'Ej: 20',
                    prefixIcon: Icon(Icons.scale_outlined),
                    helperText: autoHelper,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: _optionalPositiveDouble,
                ),
                gap,
                TextFormField(
                  controller: _maxWeightController,
                  decoration: const InputDecoration(
                    labelText: 'Peso máximo (kg)',
                    hintText: 'Ej: 40',
                    prefixIcon: Icon(Icons.trending_up),
                    helperText: autoHelper,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final error = _optionalPositiveDouble(value);
                    if (error != null) return error;
                    final max = _double(_maxWeightController);
                    final initial = _double(_initialWeightController);
                    if (max != null && initial != null && max < initial) {
                      return 'Debe ser mayor o igual al peso inicial';
                    }
                    return null;
                  },
                ),
                gap,
                TextFormField(
                  controller: _goalController,
                  decoration: const InputDecoration(
                    labelText: 'Meta de peso (kg)',
                    hintText: 'Ej: 50',
                    prefixIcon: Icon(Icons.flag_outlined),
                    helperText: 'Opcional: el peso que quieres alcanzar',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: _optionalPositiveDouble,
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: _isLoading ? null : _handleCreate,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Crear ejercicio'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
