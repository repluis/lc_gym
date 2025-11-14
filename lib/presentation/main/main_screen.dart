import 'package:flutter/material.dart';
import '../../domain/entities/user.dart';
import '../../infrastructure/repositories/user_repository_impl.dart';
import '../../infrastructure/repositories/exercise_repository_impl.dart';
import '../../infrastructure/repositories/user_exercise_repository_impl.dart';
import '../../infrastructure/repositories/rest_time_repository_impl.dart';
import '../../infrastructure/repositories/exercise_schedule_repository_impl.dart';
import '../../infrastructure/repositories/theme_config_repository_impl.dart';
import '../../application/usecases/get_first_user_usecase.dart';
import '../../application/usecases/update_user_usecase.dart';
import '../../application/usecases/get_rest_time_by_name_usecase.dart';
import '../../application/usecases/update_rest_time_usecase.dart';
import '../../application/usecases/get_theme_config_usecase.dart';
import '../../application/usecases/save_theme_by_name_usecase.dart';
import '../../application/usecases/get_today_scheduled_exercises_usecase.dart';
import '../../application/usecases/get_all_exercises_usecase.dart';
import '../../application/usecases/add_exercise_to_schedule_usecase.dart';
import '../../application/usecases/remove_exercise_from_schedule_usecase.dart';
import '../../application/usecases/check_exercise_in_schedule_usecase.dart';
import '../../application/usecases/create_user_exercise_usecase.dart';
import '../../application/usecases/count_today_series_usecase.dart';
import '../../application/usecases/get_today_series_usecase.dart';
import '../../application/usecases/create_exercise_usecase.dart';
import '../../application/usecases/update_exercise_usecase.dart';
import '../../application/usecases/delete_exercise_usecase.dart';
import '../../application/usecases/get_deleted_exercises_usecase.dart';
import '../../application/usecases/restore_exercise_usecase.dart';
import '../home/screens/home_screen.dart';
import '../dashboard/screens/dashboard_screen.dart';
import '../settings/screens/settings_screen.dart';

class MainScreen extends StatefulWidget {
  final String title;
  final UserRepositoryImpl userRepository;
  final VoidCallback onThemeChanged;

  const MainScreen({
    super.key,
    required this.title,
    required this.userRepository,
    required this.onThemeChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  User? _currentUser;
  bool _isLoadingUser = true;
  bool _hasLoadedUser = false;
  final PageController _pageController = PageController();
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  int _currentPage = 0;

  // Repositories
  final _exerciseRepository = ExerciseRepositoryImpl();
  final _userExerciseRepository = UserExerciseRepositoryImpl();
  final _restTimeRepository = RestTimeRepositoryImpl();
  final _exerciseScheduleRepository = ExerciseScheduleRepositoryImpl();
  final _themeRepository = ThemeConfigRepositoryImpl();

  // Use cases
  late final GetFirstUserUseCase _getFirstUserUseCase;
  late final UpdateUserUseCase _updateUserUseCase;
  late final GetRestTimeByNameUseCase _getRestTimeByNameUseCase;
  late final UpdateRestTimeUseCase _updateRestTimeUseCase;
  late final GetThemeConfigUseCase _getThemeConfigUseCase;
  late final SaveThemeByNameUseCase _saveThemeByNameUseCase;
  late final GetTodayScheduledExercisesUseCase _getTodayScheduledExercisesUseCase;
  late final GetAllExercisesUseCase _getAllExercisesUseCase;
  late final AddExerciseToScheduleUseCase _addExerciseToScheduleUseCase;
  late final RemoveExerciseFromScheduleUseCase _removeExerciseFromScheduleUseCase;
  late final CheckExerciseInScheduleUseCase _checkExerciseInScheduleUseCase;
  late final CreateUserExerciseUseCase _createUserExerciseUseCase;
  late final CountTodaySeriesUseCase _countTodaySeriesUseCase;
  late final GetTodaySeriesUseCase _getTodaySeriesUseCase;
  late final CreateExerciseUseCase _createExerciseUseCase;
  late final UpdateExerciseUseCase _updateExerciseUseCase;
  late final DeleteExerciseUseCase _deleteExerciseUseCase;
  late final GetDeletedExercisesUseCase _getDeletedExercisesUseCase;
  late final RestoreExerciseUseCase _restoreExerciseUseCase;

  @override
  void initState() {
    super.initState();
    _initializeUseCases();
    _loadUser();
  }

  void _initializeUseCases() {
    _getFirstUserUseCase = GetFirstUserUseCase(widget.userRepository);
    _updateUserUseCase = UpdateUserUseCase(widget.userRepository);
    _getRestTimeByNameUseCase = GetRestTimeByNameUseCase(_restTimeRepository);
    _updateRestTimeUseCase = UpdateRestTimeUseCase(_restTimeRepository);
    _getThemeConfigUseCase = GetThemeConfigUseCase(_themeRepository);
    _saveThemeByNameUseCase = SaveThemeByNameUseCase(_themeRepository);
    _getTodayScheduledExercisesUseCase = GetTodayScheduledExercisesUseCase(
      _exerciseScheduleRepository,
      _exerciseRepository,
    );
    _getAllExercisesUseCase = GetAllExercisesUseCase(_exerciseRepository);
    _addExerciseToScheduleUseCase = AddExerciseToScheduleUseCase(_exerciseScheduleRepository);
    _removeExerciseFromScheduleUseCase = RemoveExerciseFromScheduleUseCase(_exerciseScheduleRepository);
    _checkExerciseInScheduleUseCase = CheckExerciseInScheduleUseCase(_exerciseScheduleRepository);
    _createUserExerciseUseCase = CreateUserExerciseUseCase(_userExerciseRepository, _exerciseRepository);
    _countTodaySeriesUseCase = CountTodaySeriesUseCase(_userExerciseRepository);
    _getTodaySeriesUseCase = GetTodaySeriesUseCase(_userExerciseRepository);
    _createExerciseUseCase = CreateExerciseUseCase(_exerciseRepository);
    _updateExerciseUseCase = UpdateExerciseUseCase(_exerciseRepository);
    _deleteExerciseUseCase = DeleteExerciseUseCase(_exerciseRepository);
    _getDeletedExercisesUseCase = GetDeletedExercisesUseCase(_exerciseRepository);
    _restoreExerciseUseCase = RestoreExerciseUseCase(_exerciseRepository);
  }

  Future<void> _loadUser() async {
    if (_hasLoadedUser) return;

    _hasLoadedUser = true;
    final user = await _getFirstUserUseCase.execute();

    if (mounted) {
      setState(() {
        _currentUser = user;
        _isLoadingUser = false;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    getFirstUserUseCase: _getFirstUserUseCase,
                    updateUserUseCase: _updateUserUseCase,
                    getRestTimeByNameUseCase: _getRestTimeByNameUseCase,
                    updateRestTimeUseCase: _updateRestTimeUseCase,
                    getThemeConfigUseCase: _getThemeConfigUseCase,
                    saveThemeByNameUseCase: _saveThemeByNameUseCase,
                    onThemeChanged: widget.onThemeChanged,
                    onUserChanged: () {
                      _loadUser();
                    },
                  ),
                ),
              );
            },
            tooltip: 'Configuración',
          ),
        ],
      ),
      body: _isLoadingUser
          ? const Center(child: CircularProgressIndicator())
          : _currentUser == null
              ? const Center(
                  child: Text('Usuario no encontrado'),
                )
              : PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  children: [
                    HomeScreen(
                      key: _homeKey,
                      currentUser: _currentUser!,
                      getTodayScheduledExercisesUseCase: _getTodayScheduledExercisesUseCase,
                      getAllExercisesUseCase: _getAllExercisesUseCase,
                      addExerciseToScheduleUseCase: _addExerciseToScheduleUseCase,
                      removeExerciseFromScheduleUseCase: _removeExerciseFromScheduleUseCase,
                      checkExerciseInScheduleUseCase: _checkExerciseInScheduleUseCase,
                      createUserExerciseUseCase: _createUserExerciseUseCase,
                      getRestTimeByNameUseCase: _getRestTimeByNameUseCase,
                      countTodaySeriesUseCase: _countTodaySeriesUseCase,
                      getTodaySeriesUseCase: _getTodaySeriesUseCase,
                      createExerciseUseCase: _createExerciseUseCase,
                      updateExerciseUseCase: _updateExerciseUseCase,
                      deleteExerciseUseCase: _deleteExerciseUseCase,
                      getDeletedExercisesUseCase: _getDeletedExercisesUseCase,
                      restoreExerciseUseCase: _restoreExerciseUseCase,
                    ),
                    DashboardScreen(
                      currentUser: _currentUser!,
                      getAllExercisesUseCase: _getAllExercisesUseCase,
                    ),
                  ],
                ),
      floatingActionButton: _currentUser != null && !_isLoadingUser && _currentPage == 0
          ? Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FloatingActionButton(
                  onPressed: () {
                    _homeKey.currentState?.openExerciseList();
                  },
                  heroTag: 'exercise_list',
                  child: const Icon(Icons.list),
                  tooltip: 'Ver Ejercicios',
                ),
                const SizedBox(height: 16),
                FloatingActionButton(
                  onPressed: () {
                    _homeKey.currentState?.openAddExerciseForm();
                  },
                  heroTag: 'add_exercise',
                  child: const Icon(Icons.add),
                  tooltip: 'Nuevo Ejercicio',
                ),
              ],
            )
          : null,
    );
  }
}

