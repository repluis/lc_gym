import 'package:flutter/material.dart';
import '../../../application/usecases/create_exercise_usecase.dart';

class AddExerciseScreen extends StatefulWidget {
  final CreateExerciseUseCase createExerciseUseCase;
  final VoidCallback onExerciseCreated;

  const AddExerciseScreen({
    super.key,
    required this.createExerciseUseCase,
    required this.onExerciseCreated,
  });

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

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.createExerciseUseCase.execute(
        name: _nameController.text.trim(),
        minRepetitions: _minRepetitionsController.text.isNotEmpty
            ? int.tryParse(_minRepetitionsController.text)
            : null,
        maxRepetitions: _maxRepetitionsController.text.isNotEmpty
            ? int.tryParse(_maxRepetitionsController.text)
            : null,
        initialWeight: _initialWeightController.text.isNotEmpty
            ? double.tryParse(_initialWeightController.text)
            : null,
        maxWeight: _maxWeightController.text.isNotEmpty
            ? double.tryParse(_maxWeightController.text)
            : null,
        goal: _goalController.text.isNotEmpty
            ? double.tryParse(_goalController.text)
            : null,
      );

      if (mounted) {
        Navigator.of(context).pop();
        widget.onExerciseCreated();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ejercicio creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear ejercicio: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Ejercicio'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Ejercicio',
                    hintText: 'Ej: Press de banca',
                    prefixIcon: Icon(Icons.fitness_center),
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'El nombre es requerido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _minRepetitionsController,
                  decoration: const InputDecoration(
                    labelText: 'Repeticiones Mínimas (Opcional)',
                    hintText: 'Ej: 8',
                    prefixIcon: Icon(Icons.trending_down),
                    border: OutlineInputBorder(),
                    helperText: 'Opcional - Se llenará automáticamente',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (int.tryParse(value) == null || int.parse(value) <= 0) {
                        return 'Ingresa un número válido mayor a 0';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _maxRepetitionsController,
                  decoration: const InputDecoration(
                    labelText: 'Repeticiones Máximas (Opcional)',
                    hintText: 'Ej: 12',
                    prefixIcon: Icon(Icons.trending_up),
                    border: OutlineInputBorder(),
                    helperText: 'Opcional - Se llenará automáticamente',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final maxReps = int.tryParse(value);
                      if (maxReps == null || maxReps <= 0) {
                        return 'Ingresa un número válido mayor a 0';
                      }
                      final minReps = _minRepetitionsController.text.isNotEmpty
                          ? int.tryParse(_minRepetitionsController.text)
                          : null;
                      if (minReps != null && maxReps < minReps) {
                        return 'Las máximas deben ser mayores o iguales a las mínimas';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _initialWeightController,
                  decoration: const InputDecoration(
                    labelText: 'Peso Inicial (kg) (Opcional)',
                    hintText: 'Ej: 20.0',
                    prefixIcon: Icon(Icons.scale),
                    border: OutlineInputBorder(),
                    helperText: 'Opcional - Se llenará automáticamente',
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (double.tryParse(value) == null ||
                          double.parse(value) <= 0) {
                        return 'Ingresa un peso válido mayor a 0';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _maxWeightController,
                  decoration: const InputDecoration(
                    labelText: 'Peso Máximo (kg) (Opcional)',
                    hintText: 'Ej: 20.0',
                    prefixIcon: Icon(Icons.trending_up),
                    border: OutlineInputBorder(),
                    helperText: 'Opcional - Se llenará automáticamente',
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final maxWeight = double.tryParse(value);
                      if (maxWeight == null || maxWeight <= 0) {
                        return 'Ingresa un peso válido mayor a 0';
                      }
                      final initialWeight = _initialWeightController.text.isNotEmpty
                          ? double.tryParse(_initialWeightController.text)
                          : null;
                      if (initialWeight != null && maxWeight < initialWeight) {
                        return 'El peso máximo debe ser mayor o igual al inicial';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _goalController,
                  decoration: const InputDecoration(
                    labelText: 'Meta de Peso (kg) (Opcional)',
                    hintText: 'Ej: 50.0',
                    prefixIcon: Icon(Icons.flag),
                    border: OutlineInputBorder(),
                    helperText: 'Opcional - Meta de peso a alcanzar',
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (double.tryParse(value) == null ||
                          double.parse(value) <= 0) {
                        return 'Ingresa un peso válido mayor a 0';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleCreate,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Crear Ejercicio',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

