import 'package:flutter/material.dart';
import '../../../application/usecases/catalog/get_catalog_usecase.dart';
import '../../../application/usecases/delete_exercise_usecase.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../../../application/usecases/get_deleted_exercises_usecase.dart';
import '../../../application/usecases/restore_exercise_usecase.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/value_objects/catalog.dart';
import '../../../domain/value_objects/text_normalizer.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formats.dart';
import '../../widgets/app_snackbar.dart';

/// Abre el formulario de ejercicio (null = crear). Devuelve true si guardó.
typedef OpenExerciseForm = Future<bool?> Function(Exercise? exercise);

/// Filtro especial para ejercicios sin grupo muscular.
const String _unclassifiedFilter = '__sin_clasificar__';

/// Mis ejercicios: buscar, filtrar por grupo, crear, editar, eliminar y restaurar.
class ExerciseListScreen extends StatefulWidget {
  final GetAllExercisesUseCase getAllExercisesUseCase;
  final GetCatalogUseCase getCatalogUseCase;
  final DeleteExerciseUseCase deleteExerciseUseCase;
  final GetDeletedExercisesUseCase getDeletedExercisesUseCase;
  final RestoreExerciseUseCase restoreExerciseUseCase;
  final OpenExerciseForm openExerciseForm;

  const ExerciseListScreen({
    super.key,
    required this.getAllExercisesUseCase,
    required this.getCatalogUseCase,
    required this.deleteExerciseUseCase,
    required this.getDeletedExercisesUseCase,
    required this.restoreExerciseUseCase,
    required this.openExerciseForm,
  });

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  List<Exercise> _exercises = [];
  Catalog _catalog = Catalog.empty;
  bool _isLoading = true;
  String _query = '';
  String? _filter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final (exercises, catalog) = await (
        widget.getAllExercisesUseCase.execute(),
        widget.getCatalogUseCase.execute(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _exercises = exercises;
        _catalog = catalog;
        // Si el filtro elegido ya no tiene ejercicios, se quita.
        if (_filter != null && !_availableFilterKeys.contains(_filter)) _filter = null;
      });
    } catch (e) {
      debugPrint('Error al cargar ejercicios: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudieron cargar los ejercicios');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int get _unclassifiedCount => _exercises.where((e) => !e.isClassified).length;

  Set<String> get _availableFilterKeys => {
        for (final e in _exercises) e.muscleGroupId ?? _unclassifiedFilter,
      };

  List<Exercise> get _visible => _exercises.where((e) {
        if (_filter == _unclassifiedFilter && e.isClassified) return false;
        if (_filter != null && _filter != _unclassifiedFilter && e.muscleGroupId != _filter) {
          return false;
        }
        return TextNormalizer.matches(e.name, _query);
      }).toList();

  Future<void> _openForm([Exercise? exercise]) async {
    final saved = await widget.openExerciseForm(exercise);
    if (saved == true) await _load();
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
        await _load();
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
    await _load();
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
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
            'No hay ejercicios todavía.\nToca "Nuevo" para crear el primero.',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.textSecondary),
          ),
        ),
      );
    }

    final visible = _visible;
    final filterKeys = _availableFilterKeys;
    final groupFilters = [
      for (final g in _catalog.muscleGroups)
        if (filterKeys.contains(g.id)) (g.id, g.name),
      if (filterKeys.contains(_unclassifiedFilter)) (_unclassifiedFilter, 'Sin clasificar'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s,
            AppSpacing.screen,
            0,
          ),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Buscar ejercicio...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        if (groupFilters.length > 1) ...[
          const SizedBox(height: AppSpacing.m),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              children: [
                for (final (key, label) in groupFilters)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.s),
                    child: FilterChip(
                      label: Text(label),
                      selected: _filter == key,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _filter = _filter == key ? null : key),
                    ),
                  ),
              ],
            ),
          ),
        ],
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.m,
              AppSpacing.screen,
              96, // espacio para el botón flotante
            ),
            children: [
              if (_unclassifiedCount > 0 && _filter != _unclassifiedFilter) ...[
                _UnclassifiedBanner(
                  count: _unclassifiedCount,
                  onTap: () => setState(() => _filter = _unclassifiedFilter),
                ),
                const SizedBox(height: AppSpacing.m),
              ],
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    'Ningún ejercicio coincide',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colors.textSecondary),
                  ),
                ),
              for (final exercise in visible) ...[
                _ExerciseCard(
                  exercise: exercise,
                  classification: _catalog.describe(
                    muscleGroupId: exercise.muscleGroupId,
                    equipmentId: exercise.equipmentId,
                  ),
                  onEdit: () => _openForm(exercise),
                  onDelete: () => _confirmDelete(exercise),
                ),
                const SizedBox(height: AppSpacing.m),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _UnclassifiedBanner extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _UnclassifiedBanner({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = count == 1
        ? 'Tienes 1 ejercicio sin grupo muscular'
        : 'Tienes $count ejercicios sin grupo muscular';
    return Material(
      color: colors.warningSoft,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              Icon(Icons.label_off_outlined, color: colors.warning),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Text(
                  '$text. Clasifícalos para ver tu progreso por grupo.',
                  style: TextStyle(color: colors.textPrimary),
                ),
              ),
              Text(
                'Ver',
                style: TextStyle(color: colors.warning, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final String classification;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExerciseCard({
    required this.exercise,
    required this.classification,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final e = exercise;
    final stats = [
      if (e.maxWeight != null) 'Máx. ${e.maxWeight} kg',
      if (e.minRepetitions != null && e.maxRepetitions != null)
        '${e.minRepetitions}–${e.maxRepetitions} reps',
      if (e.goal != null) 'Meta ${e.goal} kg',
    ].join(' · ');

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: AppSpacing.l, right: AppSpacing.xs),
        title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              classification.isEmpty ? 'Sin clasificar' : classification,
              style: TextStyle(color: classification.isEmpty ? colors.warning : colors.textSecondary),
            ),
            Text(stats.isEmpty ? 'Sin registros todavía' : stats),
          ],
        ),
        onTap: onEdit,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
              tooltip: 'Editar',
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: colors.error),
              onPressed: onDelete,
              tooltip: 'Eliminar',
            ),
          ],
        ),
      ),
    );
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
