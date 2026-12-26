import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../application/usecases/create_user_exercise_usecase.dart';
import '../../../application/usecases/delete_series_usecase.dart';
import '../../../application/usecases/get_rest_time_by_name_usecase.dart';
import '../../../application/usecases/get_today_series_usecase.dart';
import '../../../application/usecases/update_series_usecase.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/rest_time.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/user_exercise.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formats.dart';
import '../../widgets/app_snackbar.dart';
import '../widgets/series_form_dialog.dart';
import 'rest_timer_screen.dart';

/// Pantalla de entrenamiento: cronómetro de la serie, peso, repeticiones
/// y lista de series de hoy (con editar / eliminar).
class ExerciseWorkoutScreen extends StatefulWidget {
  final Exercise exercise;
  final User currentUser;
  final CreateUserExerciseUseCase createUserExerciseUseCase;
  final GetRestTimeByNameUseCase getRestTimeByNameUseCase;
  final GetTodaySeriesUseCase getTodaySeriesUseCase;
  final UpdateSeriesUseCase updateSeriesUseCase;
  final DeleteSeriesUseCase deleteSeriesUseCase;

  const ExerciseWorkoutScreen({
    super.key,
    required this.exercise,
    required this.currentUser,
    required this.createUserExerciseUseCase,
    required this.getRestTimeByNameUseCase,
    required this.getTodaySeriesUseCase,
    required this.updateSeriesUseCase,
    required this.deleteSeriesUseCase,
  });

  @override
  State<ExerciseWorkoutScreen> createState() => _ExerciseWorkoutScreenState();
}

class _ExerciseWorkoutScreenState extends State<ExerciseWorkoutScreen> {
  final _weightController = TextEditingController();

  // Cronómetro: se guarda la hora de inicio y el tiempo se calcula con el
  // reloj, así no se desfasa ni se detiene si la pantalla se bloquea.
  DateTime? _startedAt;
  Timer? _ticker;
  int _elapsedSeconds = 0;

  List<UserExercise> _todaySeries = [];
  bool _isLoadingSeries = true;

  bool get _isRunning => _startedAt != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.exercise.initialWeight;
    _weightController.text = initial != null && initial > 0 ? _formatWeight(initial) : '';
    _loadTodaySeries();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _loadTodaySeries() async {
    try {
      final series = await widget.getTodaySeriesUseCase.execute(
        widget.currentUser.id,
        widget.exercise.id,
      );
      if (mounted) setState(() => _todaySeries = series);
    } catch (e) {
      debugPrint('Error al cargar series de hoy: $e');
    } finally {
      if (mounted) setState(() => _isLoadingSeries = false);
    }
  }

  double? get _typedWeight {
    final value = double.tryParse(_weightController.text.replaceAll(',', '.'));
    return value != null && value > 0 ? value : null;
  }

  void _startTimer() {
    if (_typedWeight == null) {
      AppSnackBar.warning(context, 'Ingresa un peso válido antes de iniciar');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _startedAt = DateTime.now();
      _elapsedSeconds = 0;
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final startedAt = _startedAt;
      if (startedAt == null || !mounted) return;
      final elapsed = DateTime.now().difference(startedAt).inSeconds;
      if (elapsed != _elapsedSeconds) setState(() => _elapsedSeconds = elapsed);
    });
  }

  Future<void> _stopTimer() async {
    final startedAt = _startedAt;
    if (startedAt == null) return;
    _ticker?.cancel();
    final seconds = DateTime.now().difference(startedAt).inSeconds;
    setState(() {
      _startedAt = null;
      _elapsedSeconds = seconds;
    });

    final repetitions = await showRepetitionsDialog(context, widget.exercise);
    if (repetitions == null || !mounted) {
      setState(() => _elapsedSeconds = 0);
      return;
    }

    final saved = await _saveSeries(seconds: seconds, repetitions: repetitions);
    if (saved && mounted) await _showRestTimer();
  }

  Future<bool> _saveSeries({required int seconds, required int repetitions}) async {
    final weight = _typedWeight;
    if (weight == null) return false;
    try {
      final now = DateTime.now();
      await widget.createUserExerciseUseCase.execute(
        userId: widget.currentUser.id,
        exerciseId: widget.exercise.id,
        date: DateTime(now.year, now.month, now.day),
        time: DateFormats.clock(seconds),
        weight: weight,
        repetitions: repetitions,
      );
      if (mounted) AppSnackBar.success(context, 'Serie guardada');
      await _loadTodaySeries();
      return true;
    } catch (e) {
      debugPrint('Error al guardar serie: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo guardar la serie');
      return false;
    }
  }

  Future<void> _showRestTimer() async {
    final restTime =
        await widget.getRestTimeByNameUseCase.execute(RestTime.betweenSeriesName);
    if (restTime != null && restTime.totalSeconds > 0 && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RestTimerScreen(restTime: restTime)),
      );
    }
    if (mounted) setState(() => _elapsedSeconds = 0);
  }

  Future<void> _editSeries(UserExercise series) async {
    final result = await showSeriesFormDialog(context, series);
    if (result == null) return;
    try {
      await widget.updateSeriesUseCase.execute(
        series,
        weight: result.weight,
        repetitions: result.repetitions,
      );
      if (mounted) AppSnackBar.success(context, 'Serie actualizada');
      await _loadTodaySeries();
    } catch (e) {
      debugPrint('Error al actualizar serie: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo actualizar la serie');
    }
  }

  Future<void> _deleteSeries(UserExercise series, int number) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar la serie $number?'),
        content: Text('${_formatWeight(series.weight)} kg × ${series.repetitions} repeticiones'),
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
      await widget.deleteSeriesUseCase.execute(series);
      if (mounted) AppSnackBar.info(context, 'Serie eliminada');
      await _loadTodaySeries();
    } catch (e) {
      debugPrint('Error al eliminar serie: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo eliminar la serie');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise.name)),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Text(
                    _isLoadingSeries ? 'Serie' : 'Serie #${_todaySeries.length + 1}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.accent,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          Text('Cronómetro', style: theme.textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.s),
                          Text(
                            DateFormats.clock(_elapsedSeconds),
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _isRunning ? colors.textPrimary : colors.textSecondary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  TextField(
                    controller: _weightController,
                    enabled: !_isRunning,
                    decoration: const InputDecoration(
                      labelText: 'Peso (kg)',
                      prefixIcon: Icon(Icons.scale_outlined),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: _isRunning
                        ? FilledButton.icon(
                            onPressed: _stopTimer,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.error,
                              foregroundColor: colors.onStatus,
                            ),
                            icon: const Icon(Icons.stop),
                            label: const Text('Detener'),
                          )
                        : FilledButton.icon(
                            onPressed: _startTimer,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Iniciar serie'),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            flex: 2,
            child: _TodaySeriesList(
              series: _todaySeries,
              isLoading: _isLoadingSeries,
              onEdit: _editSeries,
              onDelete: _deleteSeries,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatWeight(double weight) =>
    weight == weight.roundToDouble() ? weight.toStringAsFixed(0) : weight.toString();

class _TodaySeriesList extends StatelessWidget {
  final List<UserExercise> series;
  final bool isLoading;
  final void Function(UserExercise series) onEdit;
  final void Function(UserExercise series, int number) onDelete;

  const _TodaySeriesList({
    required this.series,
    required this.isLoading,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.m,
            AppSpacing.screen,
            AppSpacing.s,
          ),
          child: Text(
            'Series de hoy',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : series.isEmpty
                  ? Center(
                      child: Text(
                        'Todavía no hay series hoy',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                      itemCount: series.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
                      itemBuilder: (context, index) {
                        final item = series[index];
                        final number = index + 1;
                        return Card(
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: colors.accentSoft,
                              foregroundColor: colors.accent,
                              child: Text(
                                '$number',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                              '${_formatWeight(item.weight)} kg × ${item.repetitions}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('Tiempo: ${item.time}'),
                            trailing: PopupMenuButton<String>(
                              tooltip: 'Opciones de la serie',
                              onSelected: (action) => action == 'edit'
                                  ? onEdit(item)
                                  : onDelete(item, number),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: ListTile(
                                    leading: Icon(Icons.edit_outlined),
                                    title: Text('Editar'),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: ListTile(
                                    leading: Icon(Icons.delete_outline, color: colors.error),
                                    title: Text('Eliminar', style: TextStyle(color: colors.error)),
                                  ),
                                ),
                              ],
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
