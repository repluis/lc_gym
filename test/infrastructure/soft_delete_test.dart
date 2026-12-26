import 'package:flutter_test/flutter_test.dart';
import 'package:gym_rep_app/application/usecases/add_exercise_to_schedule_usecase.dart';
import 'package:gym_rep_app/application/usecases/check_users_exist_usecase.dart';
import 'package:gym_rep_app/application/usecases/create_exercise_usecase.dart';
import 'package:gym_rep_app/application/usecases/create_user_usecase.dart';
import 'package:gym_rep_app/application/usecases/delete_exercise_usecase.dart';
import 'package:gym_rep_app/application/usecases/get_scheduled_exercise_ids_usecase.dart';
import 'package:gym_rep_app/application/usecases/get_today_scheduled_exercises_usecase.dart';
import 'package:gym_rep_app/application/usecases/remove_exercise_from_schedule_usecase.dart';
import 'package:gym_rep_app/application/usecases/restore_exercise_usecase.dart';
import 'package:gym_rep_app/infrastructure/repositories/exercise_repository_impl.dart';
import 'package:gym_rep_app/infrastructure/repositories/exercise_schedule_repository_impl.dart';
import 'package:gym_rep_app/infrastructure/repositories/user_repository_impl.dart';

import '../helpers/test_database.dart';

void main() {
  initTestDatabaseFactory();

  setUp(resetTestDatabase);

  test('eliminar ejercicio es lógico y se puede restaurar', () async {
    final repo = ExerciseRepositoryImpl();
    final id = await CreateExerciseUseCase(repo).execute(name: 'Remo');

    expect(await DeleteExerciseUseCase(repo).execute(id), isTrue);
    expect(await repo.getAll(), isEmpty);
    expect((await repo.getDeleted()).single.id, id);

    expect(await RestoreExerciseUseCase(repo).execute(id), isTrue);
    expect((await repo.getAll()).single.id, id);
    expect(await repo.getDeleted(), isEmpty);
  });

  test('quitar y volver a programar un ejercicio no choca con UNIQUE', () async {
    final exercises = ExerciseRepositoryImpl();
    final schedule = ExerciseScheduleRepositoryImpl();
    final add = AddExerciseToScheduleUseCase(schedule);
    final remove = RemoveExerciseFromScheduleUseCase(schedule);
    final getIds = GetScheduledExerciseIdsUseCase(schedule);
    final today = DateTime.now().weekday;
    final id = await CreateExerciseUseCase(exercises).execute(name: 'Jalón');

    await add.execute(userId: 'u', exerciseId: id, dayOfWeek: today);
    expect(await getIds.execute(userId: 'u', dayOfWeek: today), {id});

    await remove.execute(userId: 'u', exerciseId: id, dayOfWeek: today);
    expect(await getIds.execute(userId: 'u', dayOfWeek: today), isEmpty);

    await add.execute(userId: 'u', exerciseId: id, dayOfWeek: today);
    expect(await getIds.execute(userId: 'u', dayOfWeek: today), {id});
  });

  test('ejercicios de hoy respetan el orden y omiten los eliminados', () async {
    final exercises = ExerciseRepositoryImpl();
    final schedule = ExerciseScheduleRepositoryImpl();
    final add = AddExerciseToScheduleUseCase(schedule);
    final create = CreateExerciseUseCase(exercises);
    final today = DateTime.now().weekday;

    final b = await create.execute(name: 'B');
    final a = await create.execute(name: 'A');
    final c = await create.execute(name: 'C');
    for (final id in [b, a, c]) {
      await add.execute(userId: 'u', exerciseId: id, dayOfWeek: today);
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    await DeleteExerciseUseCase(exercises).execute(a);

    final result =
        await GetTodayScheduledExercisesUseCase(schedule, exercises).execute('u');
    expect(result.map((s) => s.exercise.name), ['B', 'C']);
  });

  test('registro solo con nombre y borrado lógico de usuario', () async {
    final users = UserRepositoryImpl();
    final id = await CreateUserUseCase(users).execute(firstName: 'Luis');

    final user = await users.getById(id);
    expect(user!.firstName, 'Luis');
    expect(user.lastName, '');
    expect(await CheckUsersExistUseCase(users).execute(), isTrue);

    await users.delete(id);
    expect(await CheckUsersExistUseCase(users).execute(), isFalse);
  });
}
