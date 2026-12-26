import 'package:flutter/material.dart';
import '../../../application/usecases/add_exercise_to_schedule_usecase.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../../../application/usecases/get_scheduled_exercise_ids_usecase.dart';
import '../../../application/usecases/remove_exercise_from_schedule_usecase.dart';
import '../../../domain/entities/exercise.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formats.dart';
import '../../widgets/app_snackbar.dart';

/// Programar ejercicios para el día de hoy.
/// (En la Fase 1 se agrega el selector de día de la semana.)
class AddExerciseToScheduleScreen extends StatefulWidget {
  final String userId;
  final GetAllExercisesUseCase getAllExercisesUseCase;
  final GetScheduledExerciseIdsUseCase getScheduledExerciseIdsUseCase;
  final AddExerciseToScheduleUseCase addExerciseToScheduleUseCase;
  final RemoveExerciseFromScheduleUseCase removeExerciseFromScheduleUseCase;

  const AddExerciseToScheduleScreen({
    super.key,
    required this.userId,
    required this.getAllExercisesUseCase,
    required this.getScheduledExerciseIdsUseCase,
    required this.addExerciseToScheduleUseCase,
    required this.removeExerciseFromScheduleUseCase,
  });

  @override
  State<AddExerciseToScheduleScreen> createState() =>
      _AddExerciseToScheduleScreenState();
}

class _AddExerciseToScheduleScreenState extends State<AddExerciseToScheduleScreen> {
  final int _dayOfWeek = DateTime.now().weekday;
  List<Exercise> _exercises = [];
  Set<String> _scheduledIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // 2 consultas en total (antes era una por ejercicio).
      final results = await Future.wait([
        widget.getAllExercisesUseCase.execute(),
        widget.getScheduledExerciseIdsUseCase.execute(
          userId: widget.userId,
          dayOfWeek: _dayOfWeek,
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _exercises = results[0] as List<Exercise>;
        _scheduledIds = results[1] as Set<String>;
      });
    } catch (e) {
      debugPrint('Error al cargar ejercicios: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudieron cargar los ejercicios');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggle(Exercise exercise, bool schedule) async {
    // Se actualiza la vista primero y se revierte si falla.
    setState(() {
      schedule ? _scheduledIds.add(exercise.id) : _scheduledIds.remove(exercise.id);
    });
    try {
      if (schedule) {
        await widget.addExerciseToScheduleUseCase.execute(
          userId: widget.userId,
          exerciseId: exercise.id,
          dayOfWeek: _dayOfWeek,
        );
      } else {
        await widget.removeExerciseFromScheduleUseCase.execute(
          userId: widget.userId,
          exerciseId: exercise.id,
          dayOfWeek: _dayOfWeek,
        );
      }
    } catch (e) {
      debugPrint('Error al cambiar programación: $e');
      if (!mounted) return;
      setState(() {
        schedule ? _scheduledIds.remove(exercise.id) : _scheduledIds.add(exercise.id);
      });
      AppSnackBar.error(context, 'No se pudo cambiar la programación');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Programar · ${DateFormats.weekdayName(_dayOfWeek)}'),
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_exercises.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            'No hay ejercicios todavía.\nCrea uno con el botón + del inicio.',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.textSecondary),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.screen),
      itemCount: _exercises.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
      itemBuilder: (context, index) {
        final exercise = _exercises[index];
        final maxWeight = exercise.maxWeight;
        return Card(
          child: SwitchListTile(
            value: _scheduledIds.contains(exercise.id),
            onChanged: (value) => _toggle(exercise, value),
            title: Text(
              exercise.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              maxWeight != null ? 'Peso máximo: $maxWeight kg' : 'Peso máximo: sin registros',
            ),
          ),
        );
      },
    );
  }
}
