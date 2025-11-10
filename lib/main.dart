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
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            if (_isLoadingUser)
              const CircularProgressIndicator()
            else if (_currentUser != null)
              Text(
                '${_currentUser!.firstName} ${_currentUser!.lastName}',
                style: Theme.of(context).textTheme.headlineMedium,
              )
            else
              Text(
                'Usuario no encontrado',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
          ],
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

