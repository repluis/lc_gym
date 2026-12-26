import 'package:flutter/material.dart';
import '../../../application/usecases/delete_exercise_usecase.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../../../application/usecases/get_deleted_exercises_usecase.dart';
import '../../../application/usecases/restore_exercise_usecase.dart';
import '../../../application/usecases/update_exercise_usecase.dart';
import '../../../domain/entities/exercise.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formats.dart';
import '../../widgets/app_snackbar.dart';
import 'edit_exercise_screen.dart';

/// Mis ejercicios: listar, editar, eliminar y restaurar eliminados.
class ExerciseListScreen extends StatefulWidget {
  final GetAllExercisesUseCase getAllExercisesUseCase;
  final UpdateExerciseUseCase updateExerciseUseCase;
  final DeleteExerciseUseCase deleteExerciseUseCase;
  final GetDeletedExercisesUseCase getDeletedExercisesUseCase;
  final RestoreExerciseUseCase restoreExerciseUseCase;

  const ExerciseListScreen({
    super.key,
    required this.getAllExercisesUseCase,
    required this.updateExerciseUseCase,
    required this.deleteExerciseUseCase,
    required this.getDeletedExercisesUseCase,
    required this.restoreExerciseUseCase,
  });

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  List<Exercise> _exercises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    try {
      final exercises = await widget.getAllExercisesUseCase.execute();
      if (mounted) setState(() => _exercises = exercises);
    } catch (e) {
      debugPrint('Error al cargar ejercicios: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudieron cargar los ejercicios');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openEdit(Exercise exercise) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditExerciseScreen(
          exercise: exercise,
          updateExerciseUseCase: widget.updateExerciseUseCase,
        ),
      ),
    );
    if (updated == true) await _loadExercises();
  }

  Future<void> _confirmDelete(Exercise exercise) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar ejercicio?'),
        content: Text(
          '"${exercise.name}" pasará a Eliminados. Podrás restaurarlo cuando quieras.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: context.colors.onStatus,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final success = await widget.deleteExerciseUseCase.execute(exercise.id);
      if (!mounted) return;
      if (success) {
        AppSnackBar.info(context, '"${exercise.name}" eliminado');
        await _loadExercises();
      } else {
        AppSnackBar.error(context, 'No se pudo eliminar el ejercicio');
      }
    } catch (e) {
      debugPrint('Error al eliminar ejercicio: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo eliminar el ejercicio');
    }
  }

  Future<void> _showDeletedExercises() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DeletedExercisesSheet(
        getDeletedExercisesUseCase: widget.getDeletedExercisesUseCase,
        restoreExerciseUseCase: widget.restoreExerciseUseCase,
      ),
    );
    await _loadExercises();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis ejercicios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore_from_trash_outlined),
            onPressed: _showDeletedExercises,
            tooltip: 'Ejercicios eliminados',
          ),
        ],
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
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
      itemBuilder: (context, index) {
        final exercise = _exercises[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.only(left: AppSpacing.l, right: AppSpacing.xs),
            title: Text(
              exercise.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${_repsText(exercise)}\n${_weightText(exercise)}'),
            isThreeLine: true,
            onTap: () => _openEdit(exercise),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openEdit(exercise),
                  tooltip: 'Editar',
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: context.colors.error),
                  onPressed: () => _confirmDelete(exercise),
                  tooltip: 'Eliminar',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _repsText(Exercise e) => e.minRepetitions != null && e.maxRepetitions != null
      ? 'Reps: ${e.minRepetitions}–${e.maxRepetitions}'
      : 'Reps: sin registros';

  String _weightText(Exercise e) {
    if (e.initialWeight != null && e.maxWeight != null) {
      return 'Peso: ${e.initialWeight} kg → ${e.maxWeight} kg';
    }
    if (e.maxWeight != null) return 'Peso máximo: ${e.maxWeight} kg';
    if (e.initialWeight != null) return 'Peso inicial: ${e.initialWeight} kg';
    return 'Peso: sin registros';
  }
}

/// Hoja inferior con los ejercicios eliminados y el botón Restaurar.
class _DeletedExercisesSheet extends StatefulWidget {
  final GetDeletedExercisesUseCase getDeletedExercisesUseCase;
  final RestoreExerciseUseCase restoreExerciseUseCase;

  const _DeletedExercisesSheet({
    required this.getDeletedExercisesUseCase,
    required this.restoreExerciseUseCase,
  });

  @override
  State<_DeletedExercisesSheet> createState() => _DeletedExercisesSheetState();
}

class _DeletedExercisesSheetState extends State<_DeletedExercisesSheet> {
  List<Exercise> _deleted = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final deleted = await widget.getDeletedExercisesUseCase.execute();
    if (mounted) {
      setState(() {
        _deleted = deleted;
        _isLoading = false;
      });
    }
  }

  Future<void> _restore(Exercise exercise) async {
    final success = await widget.restoreExerciseUseCase.execute(exercise.id);
    if (!mounted) return;
    if (success) {
      AppSnackBar.success(context, '"${exercise.name}" restaurado');
      await _load();
    } else {
      AppSnackBar.error(context, 'No se pudo restaurar el ejercicio');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Text(
                'Ejercicios eliminados',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_deleted.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  'No hay ejercicios eliminados',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.textSecondary),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.l,
                  ),
                  itemCount: _deleted.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
                  itemBuilder: (context, index) {
                    final exercise = _deleted[index];
                    return Card(
                      child: ListTile(
                        title: Text(exercise.name),
                        subtitle: Text(
                          'Eliminado el ${DateFormats.shortDate(exercise.updatedAt)}',
                        ),
                        trailing: OutlinedButton.icon(
                          onPressed: () => _restore(exercise),
                          icon: const Icon(Icons.restore, size: 18),
                          label: const Text('Restaurar'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
