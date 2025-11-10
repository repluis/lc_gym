import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/rest_time.dart';
import '../../../application/usecases/get_first_user_usecase.dart';
import '../../../application/usecases/update_user_usecase.dart';
import '../../../application/usecases/get_rest_time_by_name_usecase.dart';
import '../../../application/usecases/update_rest_time_usecase.dart';
import '../../../application/usecases/get_theme_config_usecase.dart';
import '../../../application/usecases/save_theme_config_usecase.dart';
import '../../theme/services/theme_service.dart';

class SettingsScreen extends StatefulWidget {
  final GetFirstUserUseCase getFirstUserUseCase;
  final UpdateUserUseCase updateUserUseCase;
  final GetRestTimeByNameUseCase getRestTimeByNameUseCase;
  final UpdateRestTimeUseCase updateRestTimeUseCase;
  final GetThemeConfigUseCase getThemeConfigUseCase;
  final SaveThemeConfigUseCase saveThemeConfigUseCase;
  final VoidCallback onThemeChanged;
  final VoidCallback onUserChanged;

  const SettingsScreen({
    super.key,
    required this.getFirstUserUseCase,
    required this.updateUserUseCase,
    required this.getRestTimeByNameUseCase,
    required this.updateRestTimeUseCase,
    required this.getThemeConfigUseCase,
    required this.saveThemeConfigUseCase,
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

  // Colores
  Color _primaryColor = Colors.black87;
  Color _secondaryColor = Colors.grey;
  Color _buttonColor = Colors.blue;
  Color _textColor = Colors.black;
  Color _iconColor = Colors.black;
  Color _backgroundColor = Colors.white;
  Color _surfaceColor = Colors.grey.shade100;
  Color _errorColor = Colors.red;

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

      // Cargar configuración de colores
      final themeConfig = await widget.getThemeConfigUseCase.execute();
      if (themeConfig != null) {
        setState(() {
          _primaryColor = ThemeService.intToColor(themeConfig.primaryColor);
          _secondaryColor = ThemeService.intToColor(themeConfig.secondaryColor);
          _buttonColor = ThemeService.intToColor(themeConfig.buttonColor);
          _textColor = ThemeService.intToColor(themeConfig.textColor);
          _iconColor = ThemeService.intToColor(themeConfig.iconColor);
          _backgroundColor = ThemeService.intToColor(themeConfig.backgroundColor);
          _surfaceColor = ThemeService.intToColor(themeConfig.surfaceColor);
          _errorColor = ThemeService.intToColor(themeConfig.errorColor);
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

      // Guardar colores
      await widget.saveThemeConfigUseCase.execute(
        primaryColor: ThemeService.colorToInt(_primaryColor),
        secondaryColor: ThemeService.colorToInt(_secondaryColor),
        buttonColor: ThemeService.colorToInt(_buttonColor),
        textColor: ThemeService.colorToInt(_textColor),
        iconColor: ThemeService.colorToInt(_iconColor),
        backgroundColor: ThemeService.colorToInt(_backgroundColor),
        surfaceColor: ThemeService.colorToInt(_surfaceColor),
        errorColor: ThemeService.colorToInt(_errorColor),
      );
      widget.onThemeChanged();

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

  void _showColorPicker(String title, Color currentColor, Function(Color) onColorChanged) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: currentColor,
            onColorChanged: onColorChanged,
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSelector(
    String label,
    Color color,
    Function(Color) onColorChanged,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade300),
          ),
        ),
        title: Text(label),
        subtitle: Text(
          '#${color.value.toRadixString(16).substring(2).toUpperCase()}',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => _showColorPicker(label, color, onColorChanged),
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

            // Sección: Colores
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Colores de la Aplicación',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            _buildColorSelector(
              'Color Primario',
              _primaryColor,
              (color) => setState(() => _primaryColor = color),
            ),
            _buildColorSelector(
              'Color Secundario',
              _secondaryColor,
              (color) => setState(() => _secondaryColor = color),
            ),
            _buildColorSelector(
              'Color de Botones',
              _buttonColor,
              (color) => setState(() => _buttonColor = color),
            ),
            _buildColorSelector(
              'Color de Texto',
              _textColor,
              (color) => setState(() => _textColor = color),
            ),
            _buildColorSelector(
              'Color de Iconos',
              _iconColor,
              (color) => setState(() => _iconColor = color),
            ),
            _buildColorSelector(
              'Color de Fondo',
              _backgroundColor,
              (color) => setState(() => _backgroundColor = color),
            ),
            _buildColorSelector(
              'Color de Superficie',
              _surfaceColor,
              (color) => setState(() => _surfaceColor = color),
            ),
            _buildColorSelector(
              'Color de Error',
              _errorColor,
              (color) => setState(() => _errorColor = color),
            ),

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

