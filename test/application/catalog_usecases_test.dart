import 'package:flutter_test/flutter_test.dart';
import 'package:gym_rep_app/application/usecases/catalog/add_custom_equipment_usecase.dart';
import 'package:gym_rep_app/application/usecases/catalog/add_custom_exercise_template_usecase.dart';
import 'package:gym_rep_app/application/usecases/catalog/add_custom_muscle_group_usecase.dart';
import 'package:gym_rep_app/application/usecases/catalog/delete_custom_catalog_item_usecase.dart';
import 'package:gym_rep_app/application/usecases/catalog/get_catalog_usecase.dart';
import 'package:gym_rep_app/application/usecases/create_exercise_usecase.dart';
import 'package:gym_rep_app/application/usecases/get_exercise_schedule_days_usecase.dart';
import 'package:gym_rep_app/application/usecases/set_exercise_schedule_days_usecase.dart';
import 'package:gym_rep_app/application/usecases/update_exercise_usecase.dart';
import 'package:gym_rep_app/domain/entities/equipment.dart';
import 'package:gym_rep_app/domain/value_objects/text_normalizer.dart';
import 'package:gym_rep_app/infrastructure/database/seeds/catalog_seed.dart';
import 'package:gym_rep_app/infrastructure/repositories/catalog_repository_impl.dart';
import 'package:gym_rep_app/infrastructure/repositories/exercise_repository_impl.dart';
import 'package:gym_rep_app/infrastructure/repositories/exercise_schedule_repository_impl.dart';

import '../helpers/test_database.dart';

void main() {
  initTestDatabaseFactory();

  late CatalogRepositoryImpl catalogRepo;
  late GetCatalogUseCase getCatalog;

  setUp(() async {
    await resetTestDatabase();
    catalogRepo = CatalogRepositoryImpl();
    getCatalog = GetCatalogUseCase(catalogRepo);
  });

  group('Catálogo', () {
    test('la semilla carga grupos, equipos y ejercicios con relaciones válidas', () async {
      final catalog = await getCatalog.execute();
      expect(catalog.muscleGroups, hasLength(CatalogSeed.muscleGroups.length));
      expect(catalog.equipment, hasLength(CatalogSeed.equipment.length));
      expect(catalog.templates, hasLength(CatalogSeed.exerciseTemplates.length));

      // Cada equipo y plantilla apunta a grupos/equipos que existen.
      for (final e in catalog.equipment) {
        expect(catalog.groupById(e.muscleGroupId), isNotNull, reason: e.id);
      }
      for (final t in catalog.templates) {
        expect(catalog.groupById(t.muscleGroupId), isNotNull, reason: t.id);
        expect(catalog.equipmentById(t.equipmentId), isNotNull, reason: t.id);
      }

      final press = catalog.templates.firstWhere((t) => t.id == 'tpl_prensa');
      expect(
        catalog.describe(muscleGroupId: press.muscleGroupId, equipmentId: press.equipmentId),
        'Cuádriceps · Prensa de piernas 45°',
      );
    });

    test('lo escrito por el usuario se guarda, aparece primero y no se duplica', () async {
      final addEquipment = AddCustomEquipmentUseCase(catalogRepo);
      final first = await addEquipment.execute('Prensa horizontal Hammer');
      final again = await addEquipment.execute('  prensa HORIZONTAL hammer ');
      expect(again.id, first.id);

      // Coincide con uno del catálogo base ignorando tildes: no crea otro.
      final base = await addEquipment.execute('extension de cuadriceps');
      expect(base.id, 'eq_ext_cuadriceps');

      final catalog = await getCatalog.execute();
      expect(catalog.equipment.first.id, first.id);
      expect(catalog.equipment.first.isCustom, isTrue);
      expect(catalog.equipment.first.type, EquipmentType.other);
    });

    test('solo se pueden borrar los elementos personalizados', () async {
      final group = await AddCustomMuscleGroupUseCase(catalogRepo).execute('Trapecio');
      final template = await AddCustomExerciseTemplateUseCase(catalogRepo)
          .execute('Encogimientos', muscleGroupId: group.id);
      final delete = DeleteCustomCatalogItemUseCase(catalogRepo);

      expect(await delete.execute(CatalogItemKind.muscleGroup, 'mg_pecho'), isFalse);
      expect(await delete.execute(CatalogItemKind.template, template.id), isTrue);
      expect(await delete.execute(CatalogItemKind.muscleGroup, group.id), isTrue);

      final catalog = await getCatalog.execute();
      expect(catalog.groupById('mg_pecho'), isNotNull);
      expect(catalog.groupById(group.id), isNull);
      expect(catalog.templates.any((t) => t.id == template.id), isFalse);
    });
  });

  group('Ejercicios', () {
    test('no se permiten dos ejercicios con el mismo nombre', () async {
      final repo = ExerciseRepositoryImpl();
      final create = CreateExerciseUseCase(repo);
      await create.execute(name: 'Press de banca', muscleGroupId: 'mg_pecho');

      expect(
        () => create.execute(name: 'press  de BANCA'),
        throwsA(isA<DuplicateExerciseNameException>()),
      );

      final otherId = await create.execute(name: 'Remo');
      final other = await repo.getById(otherId);
      expect(
        () => UpdateExerciseUseCase(repo).execute(other!.copyWith(name: 'Press de Banca')),
        throwsA(isA<DuplicateExerciseNameException>()),
      );
    });

    test('se guardan grupo, equipo y plantilla, y se pueden quitar', () async {
      final repo = ExerciseRepositoryImpl();
      final id = await CreateExerciseUseCase(repo).execute(
        name: 'Prensa de piernas',
        muscleGroupId: 'mg_cuadriceps',
        equipmentId: 'eq_prensa_45',
        templateId: 'tpl_prensa',
      );
      var exercise = (await repo.getById(id))!;
      expect(exercise.isClassified, isTrue);
      expect(exercise.equipmentId, 'eq_prensa_45');
      expect(exercise.templateId, 'tpl_prensa');

      await UpdateExerciseUseCase(repo).execute(
        exercise.copyWith(clearEquipment: true, equipmentId: null),
      );
      exercise = (await repo.getById(id))!;
      expect(exercise.equipmentId, isNull);
      expect(exercise.muscleGroupId, 'mg_cuadriceps');
    });

    test('definir los días de la semana agrega y quita programaciones', () async {
      final exercises = ExerciseRepositoryImpl();
      final schedule = ExerciseScheduleRepositoryImpl();
      final setDays = SetExerciseScheduleDaysUseCase(schedule);
      final getDays = GetExerciseScheduleDaysUseCase(schedule);
      final id = await CreateExerciseUseCase(exercises).execute(name: 'Sentadilla');

      await setDays.execute(userId: 'u', exerciseId: id, days: {1, 3, 5});
      expect(await getDays.execute(userId: 'u', exerciseId: id), {1, 3, 5});

      await setDays.execute(userId: 'u', exerciseId: id, days: {3, 6});
      expect(await getDays.execute(userId: 'u', exerciseId: id), {3, 6});

      await setDays.execute(userId: 'u', exerciseId: id, days: {1, 3, 6});
      expect(await getDays.execute(userId: 'u', exerciseId: id), {1, 3, 6});
    });
  });

  group('TextNormalizer', () {
    test('ignora mayúsculas, tildes y espacios', () {
      expect(TextNormalizer.normalize('  Extensión   de Cuádriceps '), 'extension de cuadriceps');
      expect(TextNormalizer.matches('Curl femoral acostado', 'femoral cur'), isTrue);
      expect(TextNormalizer.matches('Jalón al pecho', 'jalon'), isTrue);
      expect(TextNormalizer.matches('Jalón al pecho', 'remo'), isFalse);
    });
  });
}
