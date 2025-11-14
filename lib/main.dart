import 'package:flutter/material.dart';
import 'infrastructure/database/database_helper.dart';
import 'infrastructure/repositories/user_repository_impl.dart';
import 'infrastructure/repositories/exercise_repository_impl.dart';
import 'infrastructure/repositories/user_exercise_repository_impl.dart';
import 'infrastructure/repositories/rest_time_repository_impl.dart';
import 'infrastructure/repositories/theme_config_repository_impl.dart';
import 'application/usecases/create_user_usecase.dart';
import 'application/usecases/check_users_exist_usecase.dart';
import 'application/usecases/get_first_user_usecase.dart';
import 'application/usecases/update_user_usecase.dart';
import 'application/usecases/create_exercise_usecase.dart';
import 'application/usecases/get_all_exercises_usecase.dart';
import 'application/usecases/update_exercise_usecase.dart';
import 'application/usecases/delete_exercise_usecase.dart';
import 'application/usecases/get_deleted_exercises_usecase.dart';
import 'application/usecases/restore_exercise_usecase.dart';
import 'application/usecases/create_user_exercise_usecase.dart';
import 'application/usecases/get_rest_time_by_name_usecase.dart';
import 'application/usecases/count_today_series_usecase.dart';
import 'application/usecases/get_today_series_usecase.dart';
import 'application/usecases/get_today_scheduled_exercises_usecase.dart';
import 'application/usecases/add_exercise_to_schedule_usecase.dart';
import 'application/usecases/remove_exercise_from_schedule_usecase.dart';
import 'application/usecases/check_exercise_in_schedule_usecase.dart';
import 'application/usecases/get_theme_config_usecase.dart';
import 'application/usecases/save_theme_config_usecase.dart';
import 'application/usecases/update_rest_time_usecase.dart';
import 'infrastructure/repositories/exercise_schedule_repository_impl.dart';
import 'presentation/exercises/screens/add_exercise_to_schedule_screen.dart';
import 'presentation/theme/services/theme_service.dart';
import 'presentation/settings/screens/settings_screen.dart';
import 'domain/entities/user.dart';
import 'presentation/auth/services/auth_service.dart';
import 'presentation/auth/screens/register_screen.dart';
import 'presentation/exercises/screens/add_exercise_screen.dart';
import 'presentation/exercises/screens/exercise_list_screen.dart' show ExerciseListScreen, ExerciseWorkoutScreen;
import 'infrastructure/repositories/log_repository_impl.dart';
import 'application/usecases/create_log_usecase.dart';
import 'infrastructure/services/logging_service.dart';

void main() async {
  // Initialize the widgets binding
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the database
  await DatabaseHelper.instance.database;

  // Initialize logging service
  final logRepository = LogRepositoryImpl();
  final createLogUseCase = CreateLogUseCase(logRepository);
  LoggingService.instance.initialize(createLogUseCase);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeConfigRepositoryImpl _themeRepository = ThemeConfigRepositoryImpl();
  late final GetThemeConfigUseCase _getThemeConfigUseCase;
  late final ThemeService _themeService;
  ThemeData _themeData = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.black87),
    useMaterial3: true,
  );

  @override
  void initState() {
    super.initState();
    _getThemeConfigUseCase = GetThemeConfigUseCase(_themeRepository);
    _themeService = ThemeService(_getThemeConfigUseCase);
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final theme = await _themeService.getThemeData();
    if (mounted) {
      setState(() {
        _themeData = theme;
      });
    }
  }

  void _onThemeChanged() {
    _loadTheme();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gym Rep',
      theme: _themeData,
      home: AuthWrapper(onThemeChanged: _onThemeChanged),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const AuthWrapper({
    super.key,
    required this.onThemeChanged,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _needsRegistration = false;

  // Initialize services
  late final UserRepositoryImpl _userRepository;
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _userRepository = UserRepositoryImpl();
    final checkUsersExistUseCase = CheckUsersExistUseCase(_userRepository);
    final createUserUseCase = CreateUserUseCase(_userRepository);
    _authService = AuthService(
      checkUsersExistUseCase: checkUsersExistUseCase,
      createUserUseCase: createUserUseCase,
    );

    final hasUsers = await _authService.hasRegisteredUsers();

    if (mounted) {
      setState(() {
        _needsRegistration = !hasUsers;
        _isLoading = false;
      });
    }
  }

  void _onRegisterComplete() {
    setState(() {
      _needsRegistration = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_needsRegistration) {
      return RegisterScreen(
        authService: _authService,
        onRegisterComplete: _onRegisterComplete,
      );
    }

    return MyHomePage(
      key: const ValueKey('home_page'),
      title: 'Gym Rep App',
      userRepository: _userRepository,
      onThemeChanged: widget.onThemeChanged,
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.userRepository,
    required this.onThemeChanged,
  });

  final String title;
  final UserRepositoryImpl userRepository;
  final VoidCallback onThemeChanged;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  User? _currentUser;
  bool _isLoadingUser = true;
  bool _hasLoadedUser = false;
  List<ScheduledExercise> _scheduledExercises = [];
  bool _isLoadingExercises = false;

  // Repositories and use cases - inicializados directamente
  final ExerciseRepositoryImpl _exerciseRepository = ExerciseRepositoryImpl();
  final UserExerciseRepositoryImpl _userExerciseRepository = UserExerciseRepositoryImpl();
  final RestTimeRepositoryImpl _restTimeRepository = RestTimeRepositoryImpl();
  final ExerciseScheduleRepositoryImpl _exerciseScheduleRepository = ExerciseScheduleRepositoryImpl();
  final ThemeConfigRepositoryImpl _themeRepository = ThemeConfigRepositoryImpl();
  
  // Inicializar use cases directamente usando los repositorios
  late final CreateExerciseUseCase _createExerciseUseCase = 
      CreateExerciseUseCase(_exerciseRepository);
  late final GetAllExercisesUseCase _getAllExercisesUseCase = 
      GetAllExercisesUseCase(_exerciseRepository);
  late final UpdateExerciseUseCase _updateExerciseUseCase = 
      UpdateExerciseUseCase(_exerciseRepository);
  late final DeleteExerciseUseCase _deleteExerciseUseCase = 
      DeleteExerciseUseCase(_exerciseRepository);
  late final GetDeletedExercisesUseCase _getDeletedExercisesUseCase =
      GetDeletedExercisesUseCase(_exerciseRepository);
  late final RestoreExerciseUseCase _restoreExerciseUseCase =
      RestoreExerciseUseCase(_exerciseRepository);
  late final CreateUserExerciseUseCase _createUserExerciseUseCase = 
      CreateUserExerciseUseCase(_userExerciseRepository, _exerciseRepository);
  late final GetRestTimeByNameUseCase _getRestTimeByNameUseCase = 
      GetRestTimeByNameUseCase(_restTimeRepository);
  late final CountTodaySeriesUseCase _countTodaySeriesUseCase = 
      CountTodaySeriesUseCase(_userExerciseRepository);
  late final GetTodaySeriesUseCase _getTodaySeriesUseCase = 
      GetTodaySeriesUseCase(_userExerciseRepository);
  late final GetTodayScheduledExercisesUseCase _getTodayScheduledExercisesUseCase = 
      GetTodayScheduledExercisesUseCase(_exerciseScheduleRepository, _exerciseRepository);
  late final AddExerciseToScheduleUseCase _addExerciseToScheduleUseCase = 
      AddExerciseToScheduleUseCase(_exerciseScheduleRepository);
  late final RemoveExerciseFromScheduleUseCase _removeExerciseFromScheduleUseCase = 
      RemoveExerciseFromScheduleUseCase(_exerciseScheduleRepository);
  late final CheckExerciseInScheduleUseCase _checkExerciseInScheduleUseCase =
      CheckExerciseInScheduleUseCase(_exerciseScheduleRepository);
  late final GetThemeConfigUseCase _getThemeConfigUseCase =
      GetThemeConfigUseCase(_themeRepository);
  late final SaveThemeConfigUseCase _saveThemeConfigUseCase =
      SaveThemeConfigUseCase(_themeRepository);
  late final GetFirstUserUseCase _getFirstUserUseCase =
      GetFirstUserUseCase(widget.userRepository);
  late final UpdateUserUseCase _updateUserUseCase =
      UpdateUserUseCase(widget.userRepository);
  late final UpdateRestTimeUseCase _updateRestTimeUseCase =
      UpdateRestTimeUseCase(_restTimeRepository);

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    if (_hasLoadedUser) return; // Evitar cargar múltiples veces
    
    _hasLoadedUser = true;
    final getFirstUserUseCase = GetFirstUserUseCase(widget.userRepository);
    final user = await getFirstUserUseCase.execute();
    
    if (mounted) {
    setState(() {
        _currentUser = user;
        _isLoadingUser = false;
      });
      
      // Cargar ejercicios del día después de cargar el usuario
      if (user != null) {
        _loadTodayExercises();
      }
    }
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
    if (_currentUser == null) return;
    
    setState(() {
      _isLoadingExercises = true;
    });

    try {
      final scheduled = await _getTodayScheduledExercisesUseCase.execute(_currentUser!.id);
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
    if (_currentUser == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExerciseToScheduleScreen(
          userId: _currentUser!.id,
          getAllExercisesUseCase: _getAllExercisesUseCase,
          addExerciseToScheduleUseCase: _addExerciseToScheduleUseCase,
          removeExerciseFromScheduleUseCase: _removeExerciseFromScheduleUseCase,
          checkExerciseInScheduleUseCase: _checkExerciseInScheduleUseCase,
        ),
      ),
    );

    // Recargar ejercicios programados al regresar
    _loadTodayExercises();
  }

  Future<void> _openExerciseWorkout(ScheduledExercise scheduledExercise) async {
    if (_currentUser == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseWorkoutScreen(
          exercise: scheduledExercise.exercise,
          currentUser: _currentUser!,
          createUserExerciseUseCase: _createUserExerciseUseCase,
          getRestTimeByNameUseCase: _getRestTimeByNameUseCase,
          countTodaySeriesUseCase: _countTodaySeriesUseCase,
          getTodaySeriesUseCase: _getTodaySeriesUseCase,
        ),
      ),
    );

    // Recargar ejercicios programados al regresar
    _loadTodayExercises();
  }

  Future<void> _openAddExerciseForm() async {
    if (_currentUser == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExerciseScreen(
          createExerciseUseCase: _createExerciseUseCase,
          onExerciseCreated: () {
            // Puedes refrescar la lista si es necesario
          },
        ),
      ),
    );
  }

  Future<void> _openExerciseList() async {
    if (_currentUser == null) return;

    final exercises = await _getAllExercisesUseCase.execute();

    if (mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExerciseListScreen(
            exercises: exercises,
            currentUser: _currentUser!,
            onRefresh: () {},
            createUserExerciseUseCase: _createUserExerciseUseCase,
            getRestTimeByNameUseCase: _getRestTimeByNameUseCase,
            countTodaySeriesUseCase: _countTodaySeriesUseCase,
            updateExerciseUseCase: _updateExerciseUseCase,
            deleteExerciseUseCase: _deleteExerciseUseCase,
            getAllExercisesUseCase: _getAllExercisesUseCase,
            getDeletedExercisesUseCase: _getDeletedExercisesUseCase,
            restoreExerciseUseCase: _restoreExerciseUseCase,
          ),
        ),
      );
      
      // Recargar ejercicios del día al regresar
      _loadTodayExercises();
    }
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
                    saveThemeConfigUseCase: _saveThemeConfigUseCase,
                    onThemeChanged: widget.onThemeChanged,
                    onUserChanged: () {
                      _loadUser();
                      _loadTodayExercises();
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
              : RefreshIndicator(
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
                                      text: 'Hola, ${_currentUser!.firstName}! ',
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
                ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _openExerciseList,
            heroTag: 'exercise_list',
            child: const Icon(Icons.list),
            tooltip: 'Ver Ejercicios',
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _openAddExerciseForm,
            heroTag: 'add_exercise',
            child: const Icon(Icons.add),
            tooltip: 'Nuevo Ejercicio',
          ),
        ],
      ),
    );
  }
}

