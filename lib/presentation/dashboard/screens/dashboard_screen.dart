import 'package:flutter/material.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/user_exercise.dart';
import '../../../infrastructure/repositories/user_exercise_repository_impl.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../widgets/week_bar_chart.dart';
import '../widgets/week_line_chart.dart';
import '../widgets/weight_evolution_chart.dart';
import '../widgets/exercise_distribution_pie_chart.dart';
import '../widgets/repetitions_evolution_chart.dart';
import '../widgets/goal_completion_chart.dart';
import '../widgets/monthly_frequency_chart.dart';
import '../widgets/active_vs_inactive_days_chart.dart';
import '../widgets/average_time_chart.dart';
import '../widgets/total_series_chart.dart';
import '../widgets/initial_vs_current_weight_chart.dart';
import '../widgets/total_volume_chart.dart';

class DashboardScreen extends StatefulWidget {
  final User currentUser;
  final GetAllExercisesUseCase getAllExercisesUseCase;

  const DashboardScreen({
    super.key,
    required this.currentUser,
    required this.getAllExercisesUseCase,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _userExerciseRepository = UserExerciseRepositoryImpl();
  bool _isLoading = true;
  Map<int, int> _exercisesByDay = {}; // dayOfWeek (1-7) -> count
  
  // Para el gráfico de evolución de peso
  List<Exercise> _exercises = [];
  Exercise? _selectedExercise;
  List<UserExercise> _weightHistory = [];
  bool _isLoadingWeightHistory = false;
  
  // Para todos los nuevos gráficos
  List<UserExercise> _allUserExercises = [];
  Map<String, List<UserExercise>> _exerciseHistoryMap = {}; // exerciseId -> history
  Map<String, int> _exerciseCounts = {}; // exerciseId -> count
  Map<String, String> _exerciseNames = {}; // exerciseId -> name
  Map<String, int> _monthlyData = {}; // "YYYY-MM" -> count
  int _activeDays = 0;
  int _inactiveDays = 0;
  Map<String, double> _averageTimes = {}; // exerciseId -> average time in seconds
  Map<String, int> _seriesCounts = {}; // exerciseId -> total series
  Map<String, double> _volumes = {}; // exerciseId -> total volume

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadExercises(),
      _loadAllUserExercises(),
    ]);
    _processAllData();
  }

  Future<void> _loadAllUserExercises() async {
    try {
      final allExercises = await _userExerciseRepository.getByUserId(widget.currentUser.id);
      if (mounted) {
        setState(() {
          _allUserExercises = allExercises;
        });
      }
    } catch (e) {
      // Error al cargar
    }
  }

  void _processAllData() {
    if (_allUserExercises.isEmpty || _exercises.isEmpty) return;

    // Mapa de nombres de ejercicios
    final exerciseNamesMap = <String, String>{};
    for (final exercise in _exercises) {
      exerciseNamesMap[exercise.id] = exercise.name;
    }

    // Contar ejercicios por tipo
    final exerciseCountsMap = <String, int>{};
    for (final ue in _allUserExercises) {
      exerciseCountsMap[ue.exerciseId] = (exerciseCountsMap[ue.exerciseId] ?? 0) + 1;
    }

    // Historial por ejercicio
    final exerciseHistoryMap = <String, List<UserExercise>>{};
    for (final ue in _allUserExercises) {
      if (!exerciseHistoryMap.containsKey(ue.exerciseId)) {
        exerciseHistoryMap[ue.exerciseId] = [];
      }
      exerciseHistoryMap[ue.exerciseId]!.add(ue);
    }
    for (final key in exerciseHistoryMap.keys) {
      exerciseHistoryMap[key]!.sort((a, b) => a.date.compareTo(b.date));
    }

    // Datos mensuales
    final monthlyDataMap = <String, int>{};
    for (final ue in _allUserExercises) {
      final monthKey = '${ue.date.year}-${ue.date.month.toString().padLeft(2, '0')}';
      monthlyDataMap[monthKey] = (monthlyDataMap[monthKey] ?? 0) + 1;
    }

    // Días activos vs inactivos (últimos 30 días)
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final activeDaysSet = <String>{};
    for (final ue in _allUserExercises) {
      if (ue.date.isAfter(thirtyDaysAgo)) {
        final dayKey = '${ue.date.year}-${ue.date.month}-${ue.date.day}';
        activeDaysSet.add(dayKey);
      }
    }
    final totalDays = 30;
    final activeDays = activeDaysSet.length;
    final inactiveDays = totalDays - activeDays;

    // Tiempo promedio por ejercicio
    final averageTimesMap = <String, List<int>>{}; // exerciseId -> list of times in seconds
    for (final ue in _allUserExercises) {
      if (!averageTimesMap.containsKey(ue.exerciseId)) {
        averageTimesMap[ue.exerciseId] = [];
      }
      final timeInSeconds = _timeToSeconds(ue.time);
      if (timeInSeconds > 0) {
        averageTimesMap[ue.exerciseId]!.add(timeInSeconds);
      }
    }
    final avgTimes = <String, double>{};
    for (final entry in averageTimesMap.entries) {
      if (entry.value.isNotEmpty) {
        avgTimes[entry.key] = entry.value.reduce((a, b) => a + b) / entry.value.length;
      }
    }

    // Series totales por ejercicio
    final seriesCountsMap = <String, int>{};
    for (final ue in _allUserExercises) {
      seriesCountsMap[ue.exerciseId] = (seriesCountsMap[ue.exerciseId] ?? 0) + 1;
    }

    // Volumen total por ejercicio (peso * repeticiones * series)
    final volumesMap = <String, double>{};
    for (final ue in _allUserExercises) {
      final volume = ue.weight * ue.repetitions;
      volumesMap[ue.exerciseId] = (volumesMap[ue.exerciseId] ?? 0) + volume;
    }

    if (mounted) {
      setState(() {
        _exerciseNames = exerciseNamesMap;
        _exerciseCounts = exerciseCountsMap;
        _exerciseHistoryMap = exerciseHistoryMap;
        _monthlyData = monthlyDataMap;
        _activeDays = activeDays;
        _inactiveDays = inactiveDays;
        _averageTimes = avgTimes;
        _seriesCounts = seriesCountsMap;
        _volumes = volumesMap;
      });
    }

    // Cargar datos semanales
    _loadWeekExercises();
  }

  int _timeToSeconds(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length == 3) {
        final hours = int.parse(parts[0]);
        final minutes = int.parse(parts[1]);
        final seconds = int.parse(parts[2]);
        return hours * 3600 + minutes * 60 + seconds;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  Future<void> _loadExercises() async {
    try {
      final exercises = await widget.getAllExercisesUseCase.execute();
      if (mounted) {
        setState(() {
          _exercises = exercises;
        });
      }
    } catch (e) {
      // Error al cargar ejercicios
    }
  }

  Future<void> _loadWeightHistory(String exerciseId) async {
    setState(() {
      _isLoadingWeightHistory = true;
    });

    try {
      final filteredExercises = _exerciseHistoryMap[exerciseId] ?? [];
      if (mounted) {
        setState(() {
          _weightHistory = filteredExercises;
          _isLoadingWeightHistory = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingWeightHistory = false;
        });
      }
    }
  }

  void _onExerciseSelected(Exercise? exercise) {
    setState(() {
      _selectedExercise = exercise;
      _weightHistory = [];
    });
    
    if (exercise != null) {
      _loadWeightHistory(exercise.id);
    }
  }

  Future<void> _loadWeekExercises() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Obtener todos los ejercicios del usuario
      final allExercises = await _userExerciseRepository.getByUserId(widget.currentUser.id);

      // Obtener el inicio de la semana (lunes)
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final weekStart = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
      final weekEnd = weekStart.add(const Duration(days: 7));

      // Filtrar ejercicios de esta semana
      final weekExercises = allExercises.where((exercise) {
        final exerciseDate = DateTime(
          exercise.date.year,
          exercise.date.month,
          exercise.date.day,
        );
        return exerciseDate.isAfter(weekStart.subtract(const Duration(days: 1))) &&
               exerciseDate.isBefore(weekEnd);
      }).toList();

      // Contar ejercicios por día de la semana
      final Map<int, int> exercisesByDay = {};
      for (int day = 1; day <= 7; day++) {
        exercisesByDay[day] = 0;
      }

      for (final exercise in weekExercises) {
        final exerciseDate = DateTime(
          exercise.date.year,
          exercise.date.month,
          exercise.date.day,
        );
        final dayOfWeek = exerciseDate.weekday;
        exercisesByDay[dayOfWeek] = (exercisesByDay[dayOfWeek] ?? 0) + 1;
      }

      if (mounted) {
        setState(() {
          _exercisesByDay = exercisesByDay;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ejercicios de esta semana',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 250,
                  child: WeekBarChart(
                    exercisesByDay: _exercisesByDay,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Progresión semanal',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 250,
                  child: WeekLineChart(
                    exercisesByDay: _exercisesByDay,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Evolución de peso por ejercicio',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dropdown para seleccionar ejercicio
                    DropdownButtonFormField<Exercise>(
                      value: _selectedExercise,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Seleccionar ejercicio',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                      ),
                      items: _exercises.map((exercise) {
                        return DropdownMenuItem<Exercise>(
                          value: exercise,
                          child: Text(
                            exercise.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      selectedItemBuilder: (BuildContext context) {
                        return _exercises.map<Widget>((Exercise exercise) {
                          return Text(
                            exercise.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black87,
                            ),
                          );
                        }).toList();
                      },
                      onChanged: _onExerciseSelected,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: WeightEvolutionChart(
                        selectedExercise: _selectedExercise,
                        weightHistory: _weightHistory,
                        isLoading: _isLoadingWeightHistory,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Distribución de ejercicios',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 300,
                  child: ExerciseDistributionPieChart(
                    exerciseCounts: _exerciseCounts,
                    exerciseNames: _exerciseNames,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Evolución de repeticiones',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<Exercise>(
                      value: _selectedExercise,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Seleccionar ejercicio',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      ),
                      items: _exercises.map((exercise) {
                        return DropdownMenuItem<Exercise>(
                          value: exercise,
                          child: Text(exercise.name, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      selectedItemBuilder: (BuildContext context) {
                        return _exercises.map<Widget>((Exercise exercise) {
                          return Text(exercise.name, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black87));
                        }).toList();
                      },
                      onChanged: _onExerciseSelected,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: RepetitionsEvolutionChart(
                        history: _weightHistory,
                        isLoading: _isLoadingWeightHistory,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Cumplimiento de metas',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 300,
                  child: GoalCompletionChart(
                    exercises: _exercises,
                    exerciseHistory: _exerciseHistoryMap,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Frecuencia mensual',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 250,
                  child: MonthlyFrequencyChart(
                    monthlyData: _monthlyData,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Días activos vs inactivos (últimos 30 días)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 250,
                  child: ActiveVsInactiveDaysChart(
                    activeDays: _activeDays,
                    inactiveDays: _inactiveDays,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Tiempo promedio por ejercicio',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 300,
                  child: AverageTimeChart(
                    averageTimes: _averageTimes,
                    exerciseNames: _exerciseNames,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Series totales por ejercicio',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 300,
                  child: TotalSeriesChart(
                    seriesCounts: _seriesCounts,
                    exerciseNames: _exerciseNames,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Peso inicial vs actual',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(width: 16, height: 16, color: Colors.blue, margin: const EdgeInsets.only(right: 8)),
                            const Text('Inicial', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        const SizedBox(width: 24),
                        Row(
                          children: [
                            Container(width: 16, height: 16, color: Colors.green, margin: const EdgeInsets.only(right: 8)),
                            const Text('Actual', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: InitialVsCurrentWeightChart(
                        exercises: _exercises,
                        exerciseHistory: _exerciseHistoryMap,
                        isLoading: _isLoading,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Volumen total por ejercicio',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 300,
                  child: TotalVolumeChart(
                    volumes: _volumes,
                    exerciseNames: _exerciseNames,
                    isLoading: _isLoading,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

