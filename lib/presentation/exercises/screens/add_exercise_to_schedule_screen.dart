import 'package:flutter/material.dart';
import '../../../application/usecases/add_exercise_to_schedule_usecase.dart';
import '../../../application/usecases/catalog/get_catalog_usecase.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../../../application/usecases/get_scheduled_exercise_ids_usecase.dart';
import '../../../application/usecases/remove_exercise_from_schedule_usecase.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/value_objects/catalog.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formats.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/weekday_selector.dart';

/// Programar ejercicios por día de la semana (empieza en hoy).
class AddExerciseToScheduleScreen extends StatefulWidget {
  final String userId;
  final GetAllExercisesUseCase getAllExercisesUseCase;
  final GetCatalogUseCase getCatalogUseCase;
  final GetScheduledExerciseIdsUseCase getScheduledExerciseIdsUseCase;
  final AddExerciseToScheduleUseCase addExerciseToScheduleUseCase;
  final RemoveExerciseFromScheduleUseCase removeExerciseFromScheduleUseCase;

  const AddExerciseToScheduleScreen({
    super.key,
    required this.userId,
    required this.getAllExercisesUseCase,
    required this.getCatalogUseCase,
    required this.getScheduledExerciseIdsUseCase,
    required this.addExerciseToScheduleUseCase,
    required this.removeExerciseFromScheduleUseCase,
  });

  @override
  State<AddExerciseToScheduleScreen> createState() =>
      _AddExerciseToScheduleScreenState();
}

class _AddExerciseToScheduleScreenState extends State<AddExerciseToScheduleScreen> {
  final int _today = DateTime.now().weekday;
  late int _dayOfWeek = _today;
  List<Exercise> _exercises = [];
  Catalog _catalog = Catalog.empty;
  Set<String> _scheduledIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final (exercises, catalog, ids) = await (
        widget.getAllExercisesUseCase.execute(),
        widget.getCatalogUseCase.execute(),
        widget.getScheduledExerciseIdsUseCase.execute(
          userId: widget.userId,
          dayOfWeek: _dayOfWeek,
        ),
      ).wait;
      if (!mounted) return;
      setState(() {
        _exercises = exercises;
        _catalog = catalog;
        _scheduledIds = ids;
      });
    } catch (e) {
      debugPrint('Error al cargar ejercicios: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudieron cargar los ejercicios');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _changeDay(int day) async {
    setState(() => _dayOfWeek = day);
    final ids = await widget.getScheduledExerciseIdsUseCase.execute(
      userId: widget.userId,
      dayOfWeek: day,
    );
    if (mounted && _dayOfWeek == day) setState(() => _scheduledIds = ids);
  }

  Future<void> _toggle(Exercise exercise, bool schedule) async {
    final day = _dayOfWeek;
    // Se actualiza la vista primero y se revierte si falla.
    setState(() {
      schedule ? _scheduledIds.add(exercise.id) : _scheduledIds.remove(exercise.id);
    });
    try {
      if (schedule) {
        await widget.addExerciseToScheduleUseCase.execute(
          userId: widget.userId,
          exerciseId: exercise.id,
          dayOfWeek: day,
        );
      } else {
        await widget.removeExerciseFromScheduleUseCase.execute(
          userId: widget.userId,
          exerciseId: exercise.id,
          dayOfWeek: day,
        );
      }
    } catch (e) {
      debugPrint('Error al cambiar programación: $e');
      if (!mounted) return;
      if (_dayOfWeek == day) {
        setState(() {
          schedule ? _scheduledIds.remove(exercise.id) : _scheduledIds.add(exercise.id);
        });
      }
      AppSnackBar.error(context, 'No se pudo cambiar la programación');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Programar rutina')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final theme = Theme.of(context);
    final dayName = DateFormats.weekdayName(_dayOfWeek);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s,
            AppSpacing.screen,
            AppSpacing.m,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WeekdaySelector(
                selected: {_dayOfWeek},
                multiple: false,
                highlightDay: _today,
                onChanged: (days) => _changeDay(days.first),
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                _dayOfWeek == _today ? '$dayName (hoy)' : dayName,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${_scheduledIds.length} ejercicio${_scheduledIds.length == 1 ? '' : 's'} programado${_scheduledIds.length == 1 ? '' : 's'}',
                style: TextStyle(color: context.colors.textSecondary),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: _exercises.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      'No hay ejercicios todavía.\nCrea uno desde "Mis ejercicios".',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.colors.textSecondary),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screen),
                  itemCount: _exercises.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
                  itemBuilder: (context, index) {
                    final exercise = _exercises[index];
                    final classification = _catalog.describe(
                      muscleGroupId: exercise.muscleGroupId,
                      equipmentId: exercise.equipmentId,
                    );
                    return Card(
                      child: SwitchListTile(
                        value: _scheduledIds.contains(exercise.id),
                        onChanged: (value) => _toggle(exercise, value),
                        title: Text(
                          exercise.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          classification.isEmpty ? 'Sin clasificar' : classification,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
