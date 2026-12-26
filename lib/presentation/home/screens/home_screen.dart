import 'package:flutter/material.dart';
import '../../../app/di.dart';
import '../../../application/usecases/get_today_scheduled_exercises_usecase.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/value_objects/catalog.dart';
import '../../exercises/screens/add_exercise_to_schedule_screen.dart';
import '../../exercises/screens/exercise_form_screen.dart';
import '../../exercises/screens/exercise_list_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formats.dart';
import '../../workout/screens/exercise_workout_screen.dart';

/// Inicio: saludo y ejercicios programados para hoy.
class HomeScreen extends StatefulWidget {
  final AppDependencies deps;

  const HomeScreen({super.key, required this.deps});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppDependencies get _deps => widget.deps;

  User? _currentUser;
  bool _isLoadingUser = true;
  List<ScheduledExercise> _scheduledExercises = [];
  Catalog _catalog = Catalog.empty;
  bool _isLoadingExercises = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _deps.getFirstUser.execute();
    if (!mounted) return;
    setState(() {
      _currentUser = user;
      _isLoadingUser = false;
    });
    if (user != null) _loadTodayExercises();
  }

  Future<void> _loadTodayExercises() async {
    final user = _currentUser;
    if (user == null) return;

    setState(() => _isLoadingExercises = true);
    try {
      final (scheduled, catalog) = await (
        _deps.getTodayScheduledExercises.execute(user.id),
        _deps.getCatalog.execute(),
      ).wait;
      if (mounted) {
        setState(() {
          _scheduledExercises = scheduled;
          _catalog = catalog;
        });
      }
    } catch (e) {
      debugPrint('Error al cargar ejercicios de hoy: $e');
    } finally {
      if (mounted) setState(() => _isLoadingExercises = false);
    }
  }

  Future<void> _push(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _loadTodayExercises();
  }

  void _openSchedule() {
    final user = _currentUser;
    if (user == null) return;
    _push(AddExerciseToScheduleScreen(
      userId: user.id,
      getAllExercisesUseCase: _deps.getAllExercises,
      getCatalogUseCase: _deps.getCatalog,
      getScheduledExerciseIdsUseCase: _deps.getScheduledExerciseIds,
      addExerciseToScheduleUseCase: _deps.addExerciseToSchedule,
      removeExerciseFromScheduleUseCase: _deps.removeExerciseFromSchedule,
    ));
  }

  void _openWorkout(ScheduledExercise scheduled) {
    final user = _currentUser;
    if (user == null) return;
    _push(ExerciseWorkoutScreen(
      exercise: scheduled.exercise,
      currentUser: user,
      createUserExerciseUseCase: _deps.createUserExercise,
      getRestTimeByNameUseCase: _deps.getRestTimeByName,
      getTodaySeriesUseCase: _deps.getTodaySeries,
      updateSeriesUseCase: _deps.updateSeries,
      deleteSeriesUseCase: _deps.deleteSeries,
    ));
  }

  /// Abre el formulario de ejercicio (null = crear). Devuelve true si guardó.
  Future<bool?> _openExerciseForm(Exercise? exercise) async {
    final user = _currentUser;
    if (user == null) return false;
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ExerciseFormScreen(
          userId: user.id,
          exercise: exercise,
          useCases: ExerciseFormUseCases(
            getCatalog: _deps.getCatalog,
            addCustomMuscleGroup: _deps.addCustomMuscleGroup,
            addCustomEquipment: _deps.addCustomEquipment,
            addCustomExerciseTemplate: _deps.addCustomExerciseTemplate,
            deleteCustomCatalogItem: _deps.deleteCustomCatalogItem,
            createExercise: _deps.createExercise,
            updateExercise: _deps.updateExercise,
            getExerciseScheduleDays: _deps.getExerciseScheduleDays,
            setExerciseScheduleDays: _deps.setExerciseScheduleDays,
          ),
        ),
      ),
    );
  }

  Future<void> _openAddExercise() async {
    final saved = await _openExerciseForm(null);
    if (saved == true) _loadTodayExercises();
  }

  void _openExerciseList() {
    _push(ExerciseListScreen(
      getAllExercisesUseCase: _deps.getAllExercises,
      getCatalogUseCase: _deps.getCatalog,
      deleteExerciseUseCase: _deps.deleteExercise,
      getDeletedExercisesUseCase: _deps.getDeletedExercises,
      restoreExerciseUseCase: _deps.restoreExercise,
      openExerciseForm: _openExerciseForm,
    ));
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          getFirstUserUseCase: _deps.getFirstUser,
          updateUserUseCase: _deps.updateUser,
          getRestTimeByNameUseCase: _deps.getRestTimeByName,
          updateRestTimeUseCase: _deps.updateRestTime,
          themeController: _deps.themeController,
        ),
      ),
    );
    _loadUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LC Gym'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
            tooltip: 'Configuración',
          ),
        ],
      ),
      body: _buildBody(context),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            onPressed: _openExerciseList,
            heroTag: 'exercise_list',
            tooltip: 'Mis ejercicios',
            child: const Icon(Icons.list),
          ),
          const SizedBox(height: AppSpacing.l),
          FloatingActionButton(
            onPressed: _openAddExercise,
            heroTag: 'add_exercise',
            tooltip: 'Nuevo ejercicio',
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoadingUser) {
      return const Center(child: CircularProgressIndicator());
    }
    final user = _currentUser;
    if (user == null) {
      return const Center(child: Text('Usuario no encontrado'));
    }

    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _loadTodayExercises,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.s,
          AppSpacing.screen,
          96, // espacio para los botones flotantes
        ),
        children: [
          Text(
            'Hola, ${user.firstName}',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            'Feliz ${DateFormats.weekdayName(DateTime.now().weekday).toLowerCase()}',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ejercicios de hoy',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                color: theme.colorScheme.secondary,
                onPressed: _openSchedule,
                tooltip: 'Programar ejercicios',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          if (_isLoadingExercises)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.xxl),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_scheduledExercises.isEmpty)
            _EmptyToday(onSchedule: _openSchedule)
          else
            for (final scheduled in _scheduledExercises) ...[
              _ScheduledExerciseCard(
                scheduled: scheduled,
                classification: _catalog.describe(
                  muscleGroupId: scheduled.exercise.muscleGroupId,
                  equipmentId: scheduled.exercise.equipmentId,
                ),
                onTap: () => _openWorkout(scheduled),
              ),
              const SizedBox(height: AppSpacing.m),
            ],
        ],
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  final VoidCallback onSchedule;

  const _EmptyToday({required this.onSchedule});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            Icon(Icons.fitness_center, size: 48, color: context.colors.textMuted),
            const SizedBox(height: AppSpacing.l),
            Text(
              'No hay ejercicios programados para hoy',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.l),
            OutlinedButton.icon(
              onPressed: onSchedule,
              icon: const Icon(Icons.add),
              label: const Text('Programar ejercicios'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduledExerciseCard extends StatelessWidget {
  final ScheduledExercise scheduled;
  final String classification;
  final VoidCallback onTap;

  const _ScheduledExerciseCard({
    required this.scheduled,
    required this.classification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final exercise = scheduled.exercise;
    final maxWeight = scheduled.maxWeight;
    final goal = exercise.goal;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.accentSoft,
                foregroundColor: colors.accent,
                child: const Icon(Icons.fitness_center),
              ),
              const SizedBox(width: AppSpacing.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (classification.isNotEmpty)
                      Text(
                        classification,
                        style: TextStyle(fontSize: 13, color: colors.textSecondary),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    _InfoLine(
                      icon: Icons.trending_up,
                      text: maxWeight != null
                          ? 'Peso máximo: ${maxWeight}kg'
                          : 'Peso máximo: sin registros',
                      color: maxWeight != null
                          ? colors.textSecondary
                          : colors.textMuted,
                    ),
                    if (goal != null)
                      _InfoLine(
                        icon: Icons.flag_outlined,
                        text: 'Meta: ${goal}kg',
                        color: colors.warning,
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoLine({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(text, style: TextStyle(fontSize: 14, color: color)),
        ],
      ),
    );
  }
}
