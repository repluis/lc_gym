import 'package:flutter/material.dart';
import 'infrastructure/database/database_helper.dart';
import 'infrastructure/repositories/user_repository_impl.dart';
import 'infrastructure/repositories/exercise_repository_impl.dart';
import 'infrastructure/repositories/user_exercise_repository_impl.dart';
import 'infrastructure/repositories/rest_time_repository_impl.dart';
import 'application/usecases/create_user_usecase.dart';
import 'application/usecases/check_users_exist_usecase.dart';
import 'application/usecases/get_first_user_usecase.dart';
import 'application/usecases/create_exercise_usecase.dart';
import 'application/usecases/get_all_exercises_usecase.dart';
import 'application/usecases/create_user_exercise_usecase.dart';
import 'application/usecases/get_rest_time_by_name_usecase.dart';
import 'application/usecases/count_today_series_usecase.dart';
import 'application/usecases/get_today_exercises_stats_usecase.dart';
import 'domain/entities/user.dart';
import 'presentation/auth/services/auth_service.dart';
import 'presentation/auth/screens/register_screen.dart';
import 'presentation/exercises/screens/add_exercise_screen.dart';
import 'presentation/exercises/screens/exercise_list_screen.dart';

void main() async {
  // Initialize the widgets binding
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the database
  await DatabaseHelper.instance.database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gym Rep',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black87),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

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
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.userRepository,
  });

  final String title;
  final UserRepositoryImpl userRepository;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  User? _currentUser;
  bool _isLoadingUser = true;
  bool _hasLoadedUser = false;
  List<ExerciseStats> _todayExercises = [];
  bool _isLoadingExercises = false;

  // Repositories and use cases - inicializados directamente
  final ExerciseRepositoryImpl _exerciseRepository = ExerciseRepositoryImpl();
  final UserExerciseRepositoryImpl _userExerciseRepository = UserExerciseRepositoryImpl();
  final RestTimeRepositoryImpl _restTimeRepository = RestTimeRepositoryImpl();
  
  // Inicializar use cases directamente usando los repositorios
  late final CreateExerciseUseCase _createExerciseUseCase = 
      CreateExerciseUseCase(_exerciseRepository);
  late final GetAllExercisesUseCase _getAllExercisesUseCase = 
      GetAllExercisesUseCase(_exerciseRepository);
  late final CreateUserExerciseUseCase _createUserExerciseUseCase = 
      CreateUserExerciseUseCase(_userExerciseRepository, _exerciseRepository);
  late final GetRestTimeByNameUseCase _getRestTimeByNameUseCase = 
      GetRestTimeByNameUseCase(_restTimeRepository);
  late final CountTodaySeriesUseCase _countTodaySeriesUseCase = 
      CountTodaySeriesUseCase(_userExerciseRepository);
  late final GetTodayExercisesStatsUseCase _getTodayExercisesStatsUseCase = 
      GetTodayExercisesStatsUseCase(_userExerciseRepository, _exerciseRepository);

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

  Future<void> _loadTodayExercises() async {
    if (_currentUser == null) return;
    
    setState(() {
      _isLoadingExercises = true;
    });

    try {
      final stats = await _getTodayExercisesStatsUseCase.execute(_currentUser!.id);
      if (mounted) {
        setState(() {
          _todayExercises = stats;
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
                        // Saludo al usuario
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24.0),
                          child: Text(
                            'Hola, ${_currentUser!.firstName}!',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        // Título de ejercicios de hoy
                        Text(
                          'Ejercicios de Hoy',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        // Lista de ejercicios
                        if (_isLoadingExercises)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (_todayExercises.isEmpty)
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
                                    'No hay ejercicios realizados hoy',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Comienza tu entrenamiento!',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ..._todayExercises.map((stats) => Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.fitness_center,
                                    size: 32,
                                    color: Colors.blue,
                                  ),
                                  title: Text(
                                    stats.exercise.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.repeat,
                                            size: 16,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${stats.seriesCount} ${stats.seriesCount == 1 ? 'serie' : 'series'}',
                                            style: const TextStyle(fontSize: 14),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.trending_up,
                                            size: 16,
                                            color: Colors.green,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Peso máximo: ${stats.maxWeight}kg',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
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

