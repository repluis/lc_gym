import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/user.dart';
import '../../../application/usecases/create_user_exercise_usecase.dart';
import '../../../application/usecases/get_rest_time_by_name_usecase.dart';
import '../../../application/usecases/count_today_series_usecase.dart';
import '../../../application/usecases/update_exercise_usecase.dart';
import '../../../application/usecases/delete_exercise_usecase.dart';
import '../../../application/usecases/get_today_series_usecase.dart';
import '../../../application/usecases/get_all_exercises_usecase.dart';
import '../../../application/usecases/get_deleted_exercises_usecase.dart';
import '../../../application/usecases/restore_exercise_usecase.dart';
import '../../../domain/entities/user_exercise.dart';
import 'rest_timer_screen.dart';
import 'edit_exercise_screen.dart';

class ExerciseListScreen extends StatefulWidget {
  final List<Exercise> exercises;
  final User currentUser;
  final VoidCallback onRefresh;
  final CreateUserExerciseUseCase createUserExerciseUseCase;
  final GetRestTimeByNameUseCase getRestTimeByNameUseCase;
  final CountTodaySeriesUseCase countTodaySeriesUseCase;
  final UpdateExerciseUseCase updateExerciseUseCase;
  final DeleteExerciseUseCase deleteExerciseUseCase;
  final GetAllExercisesUseCase getAllExercisesUseCase;
  final GetDeletedExercisesUseCase getDeletedExercisesUseCase;
  final RestoreExerciseUseCase restoreExerciseUseCase;

  const ExerciseListScreen({
    super.key,
    required this.exercises,
    required this.currentUser,
    required this.onRefresh,
    required this.createUserExerciseUseCase,
    required this.getRestTimeByNameUseCase,
    required this.countTodaySeriesUseCase,
    required this.updateExerciseUseCase,
    required this.deleteExerciseUseCase,
    required this.getAllExercisesUseCase,
    required this.getDeletedExercisesUseCase,
    required this.restoreExerciseUseCase,
  });

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  List<Exercise> _exercises = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _exercises = widget.exercises;
  }

  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final exercises = await widget.getAllExercisesUseCase.execute();
      if (mounted) {
        setState(() {
          _exercises = exercises;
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

  Future<void> _showDeletedExercises() async {
    // Cargar ejercicios eliminados
    final deletedExercises = await widget.getDeletedExercisesUseCase.execute();

    if (!mounted) return;

    // Mostrar diálogo con la lista de ejercicios eliminados
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_outline, color: Colors.red),
            SizedBox(width: 8),
            Text('Ejercicios Eliminados'),
          ],
        ),
        content: deletedExercises.isEmpty
            ? const SizedBox(
                width: double.maxFinite,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No hay ejercicios eliminados',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: deletedExercises.length,
                  itemBuilder: (context, index) {
                    final exercise = deletedExercises[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: Colors.grey[100],
                      child: ListTile(
                        leading: const Icon(Icons.fitness_center, color: Colors.grey),
                        title: Text(
                          exercise.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                        subtitle: Text(
                          'Eliminado: ${_formatDate(exercise.updatedAt)}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        trailing: ElevatedButton.icon(
                          onPressed: () async {
                            final success = await widget.restoreExerciseUseCase.execute(exercise.id);
                            if (mounted) {
                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Ejercicio "${exercise.name}" restaurado'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                // Recargar la lista de ejercicios activos
                                await _loadExercises();
                                // Cerrar el diálogo y recargar
                                Navigator.of(context).pop();
                                // Mostrar el diálogo nuevamente con la lista actualizada
                                _showDeletedExercises();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Error al restaurar el ejercicio'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.restore, size: 18),
                          label: const Text('Restaurar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _showDeleteConfirmation(BuildContext context, Exercise exercise) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro que quieres eliminar el ejercicio "${exercise.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final success = await widget.deleteExerciseUseCase.execute(exercise.id);
        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ejercicio eliminado exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
            // Recargar la lista de ejercicios
            await _loadExercises();
            widget.onRefresh();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error al eliminar el ejercicio'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al eliminar: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ejercicios'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ejercicios'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(
          child: Text('No hay ejercicios disponibles.\nCrea uno nuevo!'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecciona un Ejercicio'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _showDeletedExercises,
            tooltip: 'Ver ejercicios eliminados',
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _exercises.length,
        itemBuilder: (context, index) {
          final exercise = _exercises[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.fitness_center, size: 32),
              title: Text(
                exercise.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.minRepetitions != null && exercise.maxRepetitions != null
                        ? 'Reps: ${exercise.minRepetitions}-${exercise.maxRepetitions}'
                        : 'Reps: No definido',
                  ),
                  Text(
                    exercise.initialWeight != null && exercise.maxWeight != null
                        ? 'Peso: ${exercise.initialWeight}kg - ${exercise.maxWeight}kg'
                        : exercise.initialWeight != null
                            ? 'Peso inicial: ${exercise.initialWeight}kg'
                            : exercise.maxWeight != null
                                ? 'Peso máximo: ${exercise.maxWeight}kg'
                                : 'Peso: No definido',
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _showDeleteConfirmation(context, exercise),
                    tooltip: 'Eliminar ejercicio',
                  ),
                  const Icon(Icons.edit),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditExerciseScreen(
                      exercise: exercise,
                      updateExerciseUseCase: widget.updateExerciseUseCase,
                      onExerciseUpdated: () {
                        _loadExercises();
                        widget.onRefresh();
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// Pantalla de entrenamiento con cronómetro
class ExerciseWorkoutScreen extends StatefulWidget {
  final Exercise exercise;
  final User currentUser;
  final CreateUserExerciseUseCase createUserExerciseUseCase;
  final GetRestTimeByNameUseCase getRestTimeByNameUseCase;
  final CountTodaySeriesUseCase countTodaySeriesUseCase;
  final GetTodaySeriesUseCase getTodaySeriesUseCase;

  const ExerciseWorkoutScreen({
    super.key,
    required this.exercise,
    required this.currentUser,
    required this.createUserExerciseUseCase,
    required this.getRestTimeByNameUseCase,
    required this.countTodaySeriesUseCase,
    required this.getTodaySeriesUseCase,
  });

  @override
  State<ExerciseWorkoutScreen> createState() => _ExerciseWorkoutScreenState();
}

class _ExerciseWorkoutScreenState extends State<ExerciseWorkoutScreen> {
  int _seconds = 0;
  bool _isRunning = false;
  double _weight = 0.0;
  int? _repetitions;
  int _currentSeries = 0;
  bool _isLoadingSeries = true;
  List<UserExercise> _todaySeries = [];
  bool _isLoadingTodaySeries = false;
  final _weightController = TextEditingController();
  final _repetitionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _weight = widget.exercise.initialWeight ?? 0.0;
    _weightController.text = _weight > 0 ? _weight.toString() : '';
    _loadSeriesCount();
    _loadTodaySeries();
  }

  Future<void> _loadSeriesCount() async {
    final count = await widget.countTodaySeriesUseCase.execute(
      widget.currentUser.id,
      widget.exercise.id,
    );
    if (mounted) {
      setState(() {
        _currentSeries = count;
        _isLoadingSeries = false;
      });
    }
  }

  Future<void> _loadTodaySeries() async {
    setState(() {
      _isLoadingTodaySeries = true;
    });
    try {
      final series = await widget.getTodaySeriesUseCase.execute(
        widget.currentUser.id,
        widget.exercise.id,
      );
      if (mounted) {
        setState(() {
          _todaySeries = series;
          _isLoadingTodaySeries = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingTodaySeries = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repetitionsController.dispose();
    super.dispose();
  }

  void _startTimer() {
    // Validar que el peso sea mayor a 0
    final weightValue = double.tryParse(_weightController.text) ?? 0.0;
    if (weightValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un peso válido antes de iniciar'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isRunning = true;
      _seconds = 0;
      _weight = weightValue;
    });
    _runTimer();
  }

  void _runTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _isRunning) {
        setState(() {
          _seconds++;
        });
        _runTimer();
      }
    });
  }

  void _stopTimer() {
    setState(() {
      _isRunning = false;
    });
    _showRepetitionsDialog();
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _showRepetitionsDialog() async {
    final result = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Ingresa las Repeticiones'),
        content: TextField(
          controller: _repetitionsController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Número de repeticiones',
            hintText: 'Ej: 10',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(null);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final reps = int.tryParse(_repetitionsController.text);
              if (reps != null && reps > 0) {
                Navigator.of(context).pop(reps);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ingresa un número válido de repeticiones'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result != null && result > 0) {
      setState(() {
        _repetitions = result;
      });
      await _saveWorkout();
      // Mostrar cronómetro de descanso automáticamente
      await _showRestTimer();
    }
  }

  Future<void> _showRestTimer() async {
    final restTime = await widget.getRestTimeByNameUseCase.execute('descanso entre series');
    
    if (restTime != null && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RestTimerScreen(
            restTime: restTime,
            onTimerComplete: () {
              Navigator.of(context).pop();
              _resetForNextSet();
            },
            onContinueExercise: () {
              Navigator.of(context).pop();
              _resetForNextSet();
            },
          ),
        ),
      );
    } else {
      // Si no hay tiempo de descanso configurado, solo resetear
      _resetForNextSet();
    }
  }

  void _resetForNextSet() {
    setState(() {
      _seconds = 0;
      _isRunning = false;
      _repetitions = null;
      _weightController.text = _weight > 0 ? _weight.toString() : '';
      _repetitionsController.clear();
    });
    // Recargar el contador de series después de guardar
    _loadSeriesCount();
    _loadTodaySeries();
  }

  Future<void> _saveWorkout() async {
    if (_repetitions == null || _weight <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Completa todos los datos antes de guardar'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final now = DateTime.now();
      final timeString = _formatTime(_seconds);
      final date = DateTime(now.year, now.month, now.day);

      await widget.createUserExerciseUseCase.execute(
        userId: widget.currentUser.id,
        exerciseId: widget.exercise.id,
        date: date,
        time: timeString,
        weight: _weight,
        repetitions: _repetitions!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Serie guardada exitosamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
        // Recargar las series del día
        _loadTodaySeries();
        // No cerrar la pantalla, solo guardar y mostrar el cronómetro
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildWeightBarChart() {
    if (_todaySeries.isEmpty) {
      return const Center(
        child: Text(
          'No hay datos para mostrar',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Función para convertir tiempo HH:mm:ss a segundos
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

    // Calcular máximos para normalizar
    final maxWeight = _todaySeries.map((s) => s.weight).reduce((a, b) => a > b ? a : b);
    final maxRepetitions = _todaySeries.map((s) => s.repetitions.toDouble()).reduce((a, b) => a > b ? a : b);
    final maxTimeSeconds = _todaySeries.map((s) => _timeToSeconds(s.time).toDouble()).reduce((a, b) => a > b ? a : b);
    
    // Normalizar repeticiones y tiempo para que se vean proporcionales al peso
    final repetitionScale = maxWeight / maxRepetitions;
    final timeScale = maxWeight / maxTimeSeconds;

    // Preparar datos para el gráfico con barras agrupadas
    final barGroups = _todaySeries.asMap().entries.map((entry) {
      final index = entry.key;
      final serie = entry.value;
      final normalizedReps = serie.repetitions * repetitionScale;
      final normalizedTime = _timeToSeconds(serie.time) * timeScale;
      
      return BarChartGroupData(
        x: index,
        groupVertically: false, // Agrupar horizontalmente (lado a lado)
        barRods: [
          // Barra de peso
          BarChartRodData(
            toY: serie.weight,
            color: Theme.of(context).colorScheme.primary,
            width: 12,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(4),
            ),
          ),
          // Barra de repeticiones (normalizadas)
          BarChartRodData(
            toY: normalizedReps,
            color: Theme.of(context).colorScheme.secondary,
            width: 12,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(4),
            ),
          ),
          // Barra de tiempo (normalizado)
          BarChartRodData(
            toY: normalizedTime,
            color: Colors.orange,
            width: 12,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(4),
            ),
          ),
        ],
      );
    }).toList();

    // Calcular el máximo para el eje Y
    final maxY = (maxWeight * 1.2).ceilToDouble(); // 20% más para espacio visual

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: Colors.grey[800]!,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            tooltipMargin: 8,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final serieIndex = group.x.toInt();
              final serie = _todaySeries[serieIndex];
              if (rodIndex == 0) {
                // Tooltip para peso
                return BarTooltipItem(
                  'Serie ${serieIndex + 1}\nPeso: ${serie.weight}kg',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              } else if (rodIndex == 1) {
                // Tooltip para repeticiones
                return BarTooltipItem(
                  'Repeticiones: ${serie.repetitions}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              } else {
                // Tooltip para tiempo
                return BarTooltipItem(
                  'Tiempo: ${serie.time}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < _todaySeries.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const Text('');
                }
                return Text(
                  '${value.toInt()}kg',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey[300]!,
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(color: Colors.grey[300]!, width: 1),
            left: BorderSide(color: Colors.grey[300]!, width: 1),
          ),
        ),
        barGroups: barGroups,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Parte superior fija
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Número de serie del día
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: _isLoadingSeries
                        ? const Center(child: CircularProgressIndicator())
                        : Text(
                            'Serie #${_currentSeries + 1}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Text(
                            'Cronómetro',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _formatTime(_seconds),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _weightController,
                    decoration: const InputDecoration(
                      labelText: 'Peso (kg)',
                      prefixIcon: Icon(Icons.scale),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    enabled: !_isRunning,
                    onChanged: (value) {
                      _weight = double.tryParse(value) ?? 0.0;
                    },
                  ),
                  const SizedBox(height: 24),
                  if (_repetitions != null)
                    Card(
                      color: Colors.green.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Repeticiones: $_repetitions',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!_isRunning)
                        ElevatedButton.icon(
                          onPressed: () {
                            final weightValue = double.tryParse(_weightController.text) ?? 0.0;
                            if (weightValue <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Por favor ingresa un peso válido antes de iniciar'),
                                  backgroundColor: Colors.orange,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            } else {
                              _startTimer();
                            }
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Iniciar'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: _stopTimer,
                          icon: const Icon(Icons.stop),
                          label: const Text('Detener'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Gráfico de barras - Peso y Repeticiones por serie
                  if (_todaySeries.isNotEmpty) ...[
                    const Text(
                      'Peso y Repeticiones por Serie',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Leyenda del gráfico
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Peso',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Repeticiones',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Tiempo',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _buildWeightBarChart(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
          // Lista de series realizadas
          const Divider(height: 1),
          Container(
            height: 200,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'Series Realizadas Hoy',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: _isLoadingTodaySeries
                      ? const Center(child: CircularProgressIndicator())
                      : _todaySeries.isEmpty
                          ? const Center(
                              child: Text(
                                'No hay series realizadas hoy',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _todaySeries.length,
                              itemBuilder: (context, index) {
                                final serie = _todaySeries[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                    vertical: 4,
                                  ),
                                  child: ListTile(
                                    dense: true,
                                    leading: CircleAvatar(
                                      radius: 16,
                                      backgroundColor: Theme.of(context).colorScheme.primary,
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      'Serie ${index + 1}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 2),
                                        Text(
                                          'Tiempo: ${serie.time}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          'Repeticiones: ${serie.repetitions}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          'Peso: ${serie.weight}kg',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

