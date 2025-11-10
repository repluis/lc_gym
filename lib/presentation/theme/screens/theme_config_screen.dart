import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../../application/usecases/get_theme_config_usecase.dart';
import '../../../application/usecases/save_theme_config_usecase.dart';
import '../services/theme_service.dart';

class ThemeConfigScreen extends StatefulWidget {
  final GetThemeConfigUseCase getThemeConfigUseCase;
  final SaveThemeConfigUseCase saveThemeConfigUseCase;
  final VoidCallback onThemeChanged;

  const ThemeConfigScreen({
    super.key,
    required this.getThemeConfigUseCase,
    required this.saveThemeConfigUseCase,
    required this.onThemeChanged,
  });

  @override
  State<ThemeConfigScreen> createState() => _ThemeConfigScreenState();
}

class _ThemeConfigScreenState extends State<ThemeConfigScreen> {
  bool _isLoading = true;
  bool _isSaving = false;

  // Colores actuales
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
    _loadThemeConfig();
  }

  Future<void> _loadThemeConfig() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final config = await widget.getThemeConfigUseCase.execute();
      if (config != null) {
        setState(() {
          _primaryColor = ThemeService.intToColor(config.primaryColor);
          _secondaryColor = ThemeService.intToColor(config.secondaryColor);
          _buttonColor = ThemeService.intToColor(config.buttonColor);
          _textColor = ThemeService.intToColor(config.textColor);
          _iconColor = ThemeService.intToColor(config.iconColor);
          _backgroundColor = ThemeService.intToColor(config.backgroundColor);
          _surfaceColor = ThemeService.intToColor(config.surfaceColor);
          _errorColor = ThemeService.intToColor(config.errorColor);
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

  Future<void> _saveThemeConfig() async {
    setState(() {
      _isSaving = true;
    });

    try {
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

      if (mounted) {
        widget.onThemeChanged();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Configuración de colores guardada exitosamente'),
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
          title: const Text('Configuración de Colores'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Colores'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Personaliza los colores de la aplicación',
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
                onPressed: _isSaving ? null : _saveThemeConfig,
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

