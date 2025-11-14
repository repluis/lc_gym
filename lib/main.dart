import 'package:flutter/material.dart';
import 'infrastructure/database/database_helper.dart';
import 'infrastructure/repositories/user_repository_impl.dart';
import 'infrastructure/repositories/theme_config_repository_impl.dart';
import 'application/usecases/create_user_usecase.dart';
import 'application/usecases/check_users_exist_usecase.dart';
import 'application/usecases/get_theme_config_usecase.dart';
import 'presentation/auth/services/auth_service.dart';
import 'presentation/auth/screens/register_screen.dart';
import 'presentation/theme/services/theme_service.dart';
import 'infrastructure/repositories/log_repository_impl.dart';
import 'application/usecases/create_log_usecase.dart';
import 'infrastructure/services/logging_service.dart';
import 'presentation/main/main_screen.dart';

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

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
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
    WidgetsBinding.instance.addObserver(this);
    _getThemeConfigUseCase = GetThemeConfigUseCase(_themeRepository);
    _themeService = ThemeService(_getThemeConfigUseCase);
    _loadTheme();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    // Recargar el tema cuando cambie el modo del sistema
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    // Detectar el modo del sistema actual
    final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final theme = await _themeService.getThemeData(brightness);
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
      darkTheme: _themeData, // Usar el mismo tema que se carga dinámicamente
      themeMode: ThemeMode.system, // Seguir el modo del sistema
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

    return MainScreen(
      title: 'Gym Rep App',
      userRepository: _userRepository,
      onThemeChanged: widget.onThemeChanged,
    );
  }
}


