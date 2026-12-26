import 'package:flutter_test/flutter_test.dart';
import 'package:gym_rep_app/application/usecases/count_today_series_usecase.dart';
import 'package:gym_rep_app/application/usecases/create_exercise_usecase.dart';
import 'package:gym_rep_app/application/usecases/create_user_exercise_usecase.dart';
import 'package:gym_rep_app/application/usecases/delete_series_usecase.dart';
import 'package:gym_rep_app/application/usecases/get_today_series_usecase.dart';
import 'package:gym_rep_app/application/usecases/recalculate_exercise_stats_usecase.dart';
import 'package:gym_rep_app/application/usecases/update_series_usecase.dart';
import 'package:gym_rep_app/domain/entities/user_exercise.dart';
import 'package:gym_rep_app/infrastructure/repositories/exercise_repository_impl.dart';
import 'package:gym_rep_app/infrastructure/repositories/user_exercise_repository_impl.dart';

import '../helpers/test_database.dart';

void main() {
  initTestDatabaseFactory();

  const userId = 'user-1';
  late ExerciseRepositoryImpl exercises;
  late UserExerciseRepositoryImpl series;
  late CreateUserExerciseUseCase createSeries;
  late GetTodaySeriesUseCase getTodaySeries;
  late CountTodaySeriesUseCase countTodaySeries;
  late UpdateSeriesUseCase updateSeries;
  late DeleteSeriesUseCase deleteSeries;
  late String exerciseId;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  Future<void> addSeries(double weight, int reps) => createSeries.execute(
        userId: userId,
        exerciseId: exerciseId,
        date: today,
        time: '00:00:30',
        weight: weight,
        repetitions: reps,
      );

  setUp(() async {
    await resetTestDatabase();
    exercises = ExerciseRepositoryImpl();
    series = UserExerciseRepositoryImpl();
    createSeries = CreateUserExerciseUseCase(series, exercises);
    getTodaySeries = GetTodaySeriesUseCase(series);
    countTodaySeries = CountTodaySeriesUseCase(series);
    final recalc = RecalculateExerciseStatsUseCase(series, exercises);
    updateSeries = UpdateSeriesUseCase(series, recalc);
    deleteSeries = DeleteSeriesUseCase(series, recalc);
    exerciseId = await CreateExerciseUseCase(exercises).execute(name: 'Prensa');
  });

  test('guardar series actualiza peso inicial, máximo y rango de reps', () async {
    await addSeries(40, 10);
    await addSeries(50, 8);
    await addSeries(45, 12);

    final exercise = await exercises.getById(exerciseId);
    expect(exercise!.initialWeight, 40);
    expect(exercise.maxWeight, 50);
    expect(exercise.minRepetitions, 8);
    expect(exercise.maxRepetitions, 12);
  });

  test('contar y listar series de hoy ignora otros días y series eliminadas', () async {
    await addSeries(40, 10);
    await addSeries(42, 9);
    final yesterday = today.subtract(const Duration(days: 1));
    await series.create(UserExercise(
      id: 'old',
      userId: userId,
      exerciseId: exerciseId,
      date: yesterday,
      time: '00:00:30',
      weight: 100,
      repetitions: 5,
      createdAt: yesterday,
      updatedAt: yesterday,
    ));

    expect(await countTodaySeries.execute(userId, exerciseId), 2);

    final todayList = await getTodaySeries.execute(userId, exerciseId);
    expect(todayList.map((s) => s.weight), [40, 42]);

    await deleteSeries.execute(todayList.first);
    expect(await countTodaySeries.execute(userId, exerciseId), 1);
  });

  test('editar una serie mal registrada recalcula el máximo', () async {
    await addSeries(40, 10);
    await addSeries(400, 10); // error de tipeo
    expect((await exercises.getById(exerciseId))!.maxWeight, 400);

    final wrong = (await getTodaySeries.execute(userId, exerciseId)).last;
    await updateSeries.execute(wrong, weight: 45, repetitions: 10);

    final exercise = await exercises.getById(exerciseId);
    expect(exercise!.maxWeight, 45);
    expect(exercise.initialWeight, 40);
  });

  test('eliminar series recalcula máximos y los vacía si no queda ninguna', () async {
    await addSeries(40, 10);
    await addSeries(60, 6);

    var list = await getTodaySeries.execute(userId, exerciseId);
    await deleteSeries.execute(list.last);

    var exercise = await exercises.getById(exerciseId);
    expect(exercise!.maxWeight, 40);
    expect(exercise.minRepetitions, 10);

    list = await getTodaySeries.execute(userId, exerciseId);
    await deleteSeries.execute(list.single);

    exercise = await exercises.getById(exerciseId);
    expect(exercise!.maxWeight, isNull);
    expect(exercise.initialWeight, isNull);
    expect(exercise.minRepetitions, isNull);
    expect(exercise.maxRepetitions, isNull);
  });
}
