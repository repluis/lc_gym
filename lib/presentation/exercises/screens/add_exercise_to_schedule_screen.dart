import 'package:flutter/material.dart';
import '../../../domain/entities/exercise.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../../../application/usecases/add_exercise_to_schedule_usecase.dart';
import '../../../application/usecases/remove_exercise_from_schedule_usecase.dart';
import '../../../application/usecases/check_exercise_in_schedule_usecase.dart';

class AddExerciseToScheduleScreen extends StatefulWidget {
  final String userId;
  final GetAllExercisesUseCase getAllExercisesUseCase;
  final AddExerciseToScheduleUseCase addExerciseToScheduleUseCase;
  final RemoveExerciseFromScheduleUseCase removeExerciseFromScheduleUseCase;
  final CheckExerciseInScheduleUseCase checkExerciseInScheduleUseCase;

  const AddExerciseToScheduleScreen({
    super.key,
    required this.userId,
    required this.getAllExercisesUseCase,
    required this.addExerciseToScheduleUseCase,
    required this.removeExerciseFromScheduleUseCase,
    required this.checkExerciseInScheduleUseCase,
  });

  @override
  State<AddExerciseToScheduleScreen> createState() => _AddExerciseToScheduleScreenState();
}

class _AddExerciseToScheduleScreenState extends State<AddExerciseToScheduleScreen> {
  List<Exercise> _exercises = [];
  Map<String, bool> _exerciseInSchedule = {};
  bool _isLoading = true;
  final int _currentDayOfWeek = DateTime.now().weekday;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final exercises = await widget.getAllExercisesUseCase.execute();
      
      // Verificar cuáles ejercicios están en el schedule de hoy
      final Map<String, bool> inSchedule = {};
      for (final exercise in exercises) {
        final isInSchedule = await widget.checkExerciseInScheduleUseCase.execute(
          userId: widget.userId,
          exerciseId: exercise.id,
          dayOfWeek: _currentDayOfWeek,
        );
        inSchedule[exercise.id] = isInSchedule;
      }

      if (mounted) {
        setState(() {
          _exercises = exercises;
          _exerciseInSchedule = inSchedule;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar ejercicios: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleExerciseSchedule(Exercise exercise) async {
    final isInSchedule = _exerciseInSchedule[exercise.id] ?? false;

    try {
      if (isInSchedule) {
        // Remover del schedule
        await widget.removeExerciseFromScheduleUseCase.execute(
          userId: widget.userId,
          exerciseId: exercise.id,
          dayOfWeek: _currentDayOfWeek,
        );
      } else {
        // Agregar al schedule
        await widget.addExerciseToScheduleUseCase.execute(
          userId: widget.userId,
          exerciseId: exercise.id,
          dayOfWeek: _currentDayOfWeek,
        );
      }

      if (mounted) {
        setState(() {
          _exerciseInSchedule[exercise.id] = !isInSchedule;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getDayName(int dayOfWeek) {
    const days = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return days[dayOfWeek - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agregar Ejercicios - ${_getDayName(_currentDayOfWeek)}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _exercises.isEmpty
              ? const Center(
                  child: Text('No hay ejercicios disponibles.\nCrea uno nuevo!'),
                )
              : ListView.builder(
                  itemCount: _exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = _exercises[index];
                    final isInSchedule = _exerciseInSchedule[exercise.id] ?? false;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.fitness_center, size: 32),
                        title: Text(
                          exercise.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: exercise.maxWeight != null
                            ? Text('Peso máximo: ${exercise.maxWeight}kg')
                            : const Text('Peso máximo: No definido'),
                        trailing: Switch(
                          value: isInSchedule,
                          onChanged: (_) => _toggleExerciseSchedule(exercise),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

