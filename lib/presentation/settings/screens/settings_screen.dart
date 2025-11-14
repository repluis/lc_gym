import 'package:flutter/material.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/rest_time.dart';
import '../../../application/usecases/get_first_user_usecase.dart';
import '../../../application/usecases/update_user_usecase.dart';
import '../../../application/usecases/get_rest_time_by_name_usecase.dart';
import '../../../application/usecases/update_rest_time_usecase.dart';
import '../../../application/usecases/get_theme_config_usecase.dart';
import '../../../application/usecases/save_theme_by_name_usecase.dart';
import '../../theme/models/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final GetFirstUserUseCase getFirstUserUseCase;
  final UpdateUserUseCase updateUserUseCase;
  final GetRestTimeByNameUseCase getRestTimeByNameUseCase;
  final UpdateRestTimeUseCase updateRestTimeUseCase;
  final GetThemeConfigUseCase getThemeConfigUseCase;
  final SaveThemeByNameUseCase saveThemeByNameUseCase;
  final VoidCallback onThemeChanged;
  final VoidCallback onUserChanged;

  const SettingsScreen({
    super.key,
    required this.getFirstUserUseCase,
    required this.updateUserUseCase,
    required this.getRestTimeByNameUseCase,
    required this.updateRestTimeUseCase,
    required this.getThemeConfigUseCase,
    required this.saveThemeByNameUseCase,
    required this.onThemeChanged,
    required this.onUserChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = true;
  bool _isSaving = false;

  // Datos del usuario
  User? _currentUser;
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  // Datos de descanso
  RestTime? _restTime;
  final _restHoursController = TextEditingController();
  final _restMinutesController = TextEditingController();
  final _restSecondsController = TextEditingController();

  // Tema seleccionado
  AppThemeName? _selectedTheme;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _restHoursController.dispose();
    _restMinutesController.dispose();
    _restSecondsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Cargar usuario
      final user = await widget.getFirstUserUseCase.execute();
      if (user != null) {
        setState(() {
          _currentUser = user;
          _firstNameController.text = user.firstName;
          _lastNameController.text = user.lastName;
        });
      }

      // Cargar tiempo de descanso
      final restTime = await widget.getRestTimeByNameUseCase.execute('descanso entre series');
      if (restTime != null) {
        setState(() {
          _restTime = restTime;
          _restHoursController.text = restTime.hours?.toString() ?? '';
          _restMinutesController.text = restTime.minutes?.toString() ?? '';
          _restSecondsController.text = restTime.seconds?.toString() ?? '';
        });
      }

      // Cargar configuración de tema
      final themeConfig = await widget.getThemeConfigUseCase.execute();
      if (themeConfig != null && themeConfig.themeName != null) {
        setState(() {
          _selectedTheme = AppTheme.getThemeNameFromString(themeConfig.themeName);
        });
      } else {
        // Si no hay tema seleccionado, usar el primero por defecto
        setState(() {
          _selectedTheme = AppThemeName.gymDay;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar configuración: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveAll() async {
    setState(() {
      _isSaving = true;
    });

    try {
      // Guardar nombre del usuario
      if (_currentUser != null) {
        final updatedUser = _currentUser!.copyWith(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          updatedAt: DateTime.now(),
        );
        await widget.updateUserUseCase.execute(updatedUser);
        widget.onUserChanged();
      }

      // Guardar tiempo de descanso
      if (_restTime != null) {
        final updatedRestTime = _restTime!.copyWith(
          hours: _restHoursController.text.isNotEmpty
              ? int.tryParse(_restHoursController.text)
              : null,
          minutes: _restMinutesController.text.isNotEmpty
              ? int.tryParse(_restMinutesController.text)
              : null,
          seconds: _restSecondsController.text.isNotEmpty
              ? int.tryParse(_restSecondsController.text)
              : null,
          updatedAt: DateTime.now(),
        );
        await widget.updateRestTimeUseCase.execute(updatedRestTime);
      }

      // Guardar tema seleccionado
      if (_selectedTheme != null) {
        await widget.saveThemeByNameUseCase.execute(themeName: _selectedTheme!);
        widget.onThemeChanged();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Configuración guardada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar configuración: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildThemeSelector() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Tema de la Aplicación',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ...AppTheme.themes.map((theme) {
            final isSelected = _selectedTheme == theme.name;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedTheme = theme.name;
                });
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      theme.emoji,
                      style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            theme.displayName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onPrimaryContainer
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            theme.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.7)
                                  : Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Configuración'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sección: Nombre
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Información Personal',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(
                        labelText: 'Apellido',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                  ],
                ),
              ),
            ),

            // Sección: Tiempo de Descanso
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Tiempo de Descanso',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _restHoursController,
                            decoration: const InputDecoration(
                              labelText: 'Horas',
                              prefixIcon: Icon(Icons.access_time),
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _restMinutesController,
                            decoration: const InputDecoration(
                              labelText: 'Minutos',
                              prefixIcon: Icon(Icons.timer),
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _restSecondsController,
                            decoration: const InputDecoration(
                              labelText: 'Segundos',
                              prefixIcon: Icon(Icons.timer_outlined),
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Sección: Tema
            _buildThemeSelector(),

            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveAll,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Guardar Configuración',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

