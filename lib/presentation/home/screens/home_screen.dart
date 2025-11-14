import 'package:flutter/material.dart';
import '../../../domain/entities/user.dart';
import '../../../application/usecases/get_today_scheduled_exercises_usecase.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../../../application/usecases/add_exercise_to_schedule_usecase.dart';
import '../../../application/usecases/remove_exercise_from_schedule_usecase.dart';
import '../../../application/usecases/check_exercise_in_schedule_usecase.dart';
import '../../../application/usecases/create_user_exercise_usecase.dart';
import '../../../application/usecases/get_rest_time_by_name_usecase.dart';
import '../../../application/usecases/count_today_series_usecase.dart';
import '../../../application/usecases/get_today_series_usecase.dart';
import '../../../application/usecases/create_exercise_usecase.dart';
import '../../../application/usecases/update_exercise_usecase.dart';
import '../../../application/usecases/delete_exercise_usecase.dart';
import '../../../application/usecases/get_deleted_exercises_usecase.dart';
import '../../../application/usecases/restore_exercise_usecase.dart';
import '../../exercises/screens/add_exercise_to_schedule_screen.dart';
import '../../exercises/screens/add_exercise_screen.dart';
import '../../exercises/screens/exercise_list_screen.dart' show ExerciseListScreen, ExerciseWorkoutScreen;

class HomeScreen extends StatefulWidget {
  final User currentUser;
  final GetTodayScheduledExercisesUseCase getTodayScheduledExercisesUseCase;
  final GetAllExercisesUseCase getAllExercisesUseCase;
  final AddExerciseToScheduleUseCase addExerciseToScheduleUseCase;
  final RemoveExerciseFromScheduleUseCase removeExerciseFromScheduleUseCase;
  final CheckExerciseInScheduleUseCase checkExerciseInScheduleUseCase;
  final CreateUserExerciseUseCase createUserExerciseUseCase;
  final GetRestTimeByNameUseCase getRestTimeByNameUseCase;
  final CountTodaySeriesUseCase countTodaySeriesUseCase;
  final GetTodaySeriesUseCase getTodaySeriesUseCase;
  final CreateExerciseUseCase createExerciseUseCase;
  final UpdateExerciseUseCase updateExerciseUseCase;
  final DeleteExerciseUseCase deleteExerciseUseCase;
  final GetDeletedExercisesUseCase getDeletedExercisesUseCase;
  final RestoreExerciseUseCase restoreExerciseUseCase;
  const HomeScreen({
    super.key,
    required this.currentUser,
    required this.getTodayScheduledExercisesUseCase,
    required this.getAllExercisesUseCase,
    required this.addExerciseToScheduleUseCase,
    required this.removeExerciseFromScheduleUseCase,
    required this.checkExerciseInScheduleUseCase,
    required this.createUserExerciseUseCase,
    required this.getRestTimeByNameUseCase,
    required this.countTodaySeriesUseCase,
    required this.getTodaySeriesUseCase,
    required this.createExerciseUseCase,
    required this.updateExerciseUseCase,
    required this.deleteExerciseUseCase,
    required this.getDeletedExercisesUseCase,
    required this.restoreExerciseUseCase,
  });

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  List<ScheduledExercise> _scheduledExercises = [];
  bool _isLoadingExercises = false;

  @override
  void initState() {
    super.initState();
    _loadTodayExercises();
  }

  String _getDayName(int weekday) {
    const days = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    return days[(weekday - 1) % 7];
  }

  Future<void> _loadTodayExercises() async {
    setState(() {
      _isLoadingExercises = true;
    });

    try {
      final scheduled = await widget.getTodayScheduledExercisesUseCase.execute(widget.currentUser.id);
      if (mounted) {
        setState(() {
          _scheduledExercises = scheduled;
          _isLoadingExercises = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingExercises = false;
        });
      }
    }
  }

  Future<void> _openAddExerciseToSchedule() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExerciseToScheduleScreen(
          userId: widget.currentUser.id,
          getAllExercisesUseCase: widget.getAllExercisesUseCase,
          addExerciseToScheduleUseCase: widget.addExerciseToScheduleUseCase,
          removeExerciseFromScheduleUseCase: widget.removeExerciseFromScheduleUseCase,
          checkExerciseInScheduleUseCase: widget.checkExerciseInScheduleUseCase,
        ),
      ),
    );

    _loadTodayExercises();
  }

  Future<void> _openExerciseWorkout(ScheduledExercise scheduledExercise) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseWorkoutScreen(
          exercise: scheduledExercise.exercise,
          currentUser: widget.currentUser,
          createUserExerciseUseCase: widget.createUserExerciseUseCase,
          getRestTimeByNameUseCase: widget.getRestTimeByNameUseCase,
          countTodaySeriesUseCase: widget.countTodaySeriesUseCase,
          getTodaySeriesUseCase: widget.getTodaySeriesUseCase,
        ),
      ),
    );

    _loadTodayExercises();
  }

  void openAddExerciseForm() {
    _openAddExerciseForm();
  }

  void openExerciseList() {
    _openExerciseList();
  }

  Future<void> _openAddExerciseForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExerciseScreen(
          createExerciseUseCase: widget.createExerciseUseCase,
          onExerciseCreated: () {},
        ),
      ),
    );
  }

  Future<void> _openExerciseList() async {
    final exercises = await widget.getAllExercisesUseCase.execute();

    if (mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExerciseListScreen(
            exercises: exercises,
            currentUser: widget.currentUser,
            onRefresh: () {},
            createUserExerciseUseCase: widget.createUserExerciseUseCase,
            getRestTimeByNameUseCase: widget.getRestTimeByNameUseCase,
            countTodaySeriesUseCase: widget.countTodaySeriesUseCase,
            updateExerciseUseCase: widget.updateExerciseUseCase,
            deleteExerciseUseCase: widget.deleteExerciseUseCase,
            getAllExercisesUseCase: widget.getAllExercisesUseCase,
            getDeletedExercisesUseCase: widget.getDeletedExercisesUseCase,
            restoreExerciseUseCase: widget.restoreExerciseUseCase,
          ),
        ),
      );

      _loadTodayExercises();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadTodayExercises,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Saludo al usuario con día actual
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Hola, ${widget.currentUser.firstName}! ',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        TextSpan(
                          text: 'Feliz ${_getDayName(DateTime.now().weekday)} 😊',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Título de ejercicios programados para hoy
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ejercicios Programados',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle),
                  onPressed: _openAddExerciseToSchedule,
                  tooltip: 'Agregar Ejercicio',
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Lista de ejercicios programados
            if (_isLoadingExercises)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_scheduledExercises.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.fitness_center,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay ejercicios programados para hoy',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Agrega ejercicios a tu rutina!',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._scheduledExercises.map((scheduled) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.fitness_center,
                        size: 32,
                        color: Colors.blue,
                      ),
                      title: Text(
                        scheduled.exercise.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (scheduled.maxWeight != null)
                            Row(
                              children: [
                                const Icon(
                                  Icons.trending_up,
                                  size: 16,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Peso máximo: ${scheduled.maxWeight}kg',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            )
                          else
                            const Row(
                              children: [
                                Icon(
                                  Icons.trending_up,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Peso máximo: No definido',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          if (scheduled.exercise.goal != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.flag,
                                  size: 16,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Meta: ${scheduled.exercise.goal}kg',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _openExerciseWorkout(scheduled),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

