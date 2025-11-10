import '../../domain/entities/theme_config.dart';
import '../../domain/repositories/theme_config_repository.dart';

class GetThemeConfigUseCase {
  final ThemeConfigRepository _repository;

  GetThemeConfigUseCase(this._repository);

  Future<ThemeConfig?> execute() async {
    return await _repository.getThemeConfig();
  }
}

