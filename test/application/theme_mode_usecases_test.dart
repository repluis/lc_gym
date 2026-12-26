import 'package:flutter_test/flutter_test.dart';
import 'package:gym_rep_app/application/usecases/get_theme_mode_usecase.dart';
import 'package:gym_rep_app/application/usecases/save_theme_mode_usecase.dart';
import 'package:gym_rep_app/domain/value_objects/app_theme_mode.dart';
import 'package:gym_rep_app/infrastructure/repositories/app_setting_repository_impl.dart';

import '../helpers/test_database.dart';

void main() {
  initTestDatabaseFactory();

  setUp(resetTestDatabase);

  test('el modo por defecto es sistema y se guarda / actualiza', () async {
    final repo = AppSettingRepositoryImpl();
    final get = GetThemeModeUseCase(repo);
    final save = SaveThemeModeUseCase(repo);

    expect(await get.execute(), AppThemeMode.system);

    await save.execute(AppThemeMode.dark);
    expect(await get.execute(), AppThemeMode.dark);

    await save.execute(AppThemeMode.light);
    expect(await get.execute(), AppThemeMode.light);
  });

  test('un valor desconocido vuelve a sistema', () {
    expect(AppThemeMode.fromStorage('morado'), AppThemeMode.system);
    expect(AppThemeMode.fromStorage(null), AppThemeMode.system);
  });
}
