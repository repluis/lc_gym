import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../application/usecases/get_first_user_usecase.dart';
import '../../../application/usecases/get_rest_time_by_name_usecase.dart';
import '../../../application/usecases/update_rest_time_usecase.dart';
import '../../../application/usecases/update_user_usecase.dart';
import '../../../domain/entities/rest_time.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/value_objects/app_theme_mode.dart';
import '../../theme/app_spacing.dart';
import '../../theme/theme_controller.dart';
import '../../utils/catalog_labels.dart';
import '../../utils/date_formats.dart';
import '../../widgets/app_snackbar.dart';

/// Configuración: nombre, tiempo de descanso y apariencia.
class SettingsScreen extends StatefulWidget {
  final GetFirstUserUseCase getFirstUserUseCase;
  final UpdateUserUseCase updateUserUseCase;
  final GetRestTimeByNameUseCase getRestTimeByNameUseCase;
  final UpdateRestTimeUseCase updateRestTimeUseCase;
  final ThemeController themeController;

  const SettingsScreen({
    super.key,
    required this.getFirstUserUseCase,
    required this.updateUserUseCase,
    required this.getRestTimeByNameUseCase,
    required this.updateRestTimeUseCase,
    required this.themeController,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;
  bool _isSaving = false;

  User? _currentUser;
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  RestTime? _restTime;
  final _restMinutesController = TextEditingController();
  final _restSecondsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _restMinutesController.addListener(_refresh);
    _restSecondsController.addListener(_refresh);
    _loadData();
  }

  void _refresh() => setState(() {});

  int get _restTotalSeconds =>
      (int.tryParse(_restMinutesController.text) ?? 0) * 60 +
      (int.tryParse(_restSecondsController.text) ?? 0);

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _restMinutesController.dispose();
    _restSecondsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final user = await widget.getFirstUserUseCase.execute();
      final restTime = await widget.getRestTimeByNameUseCase.execute(
        RestTime.betweenSeriesName,
      );
      if (!mounted) return;
      setState(() {
        _currentUser = user;
        _firstNameController.text = user?.firstName ?? '';
        _lastNameController.text = user?.lastName ?? '';
        _restTime = restTime;
        if (restTime != null) {
          // Se muestra en minutos y segundos (las horas se suman a los minutos).
          final total = restTime.totalSeconds;
          _restMinutesController.text = (total ~/ 60).toString();
          _restSecondsController.text = (total % 60).toString();
        }
      });
    } catch (e) {
      debugPrint('Error al cargar configuración: $e');
      if (mounted) {
        AppSnackBar.error(context, 'No se pudo cargar la configuración');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final user = _currentUser;
      if (user != null) {
        await widget.updateUserUseCase.execute(
          user.copyWith(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
          ),
        );
      }

      final restTime = _restTime;
      if (restTime != null) {
        final minutes = int.tryParse(_restMinutesController.text) ?? 0;
        final seconds = int.tryParse(_restSecondsController.text) ?? 0;
        final total = minutes * 60 + seconds;
        await widget.updateRestTimeUseCase.execute(
          RestTime(
            id: restTime.id,
            name: restTime.name,
            hours: null,
            minutes: total ~/ 60,
            seconds: total % 60,
            createdAt: restTime.createdAt,
            updatedAt: DateTime.now(),
          ),
        );
      }

      if (!mounted) return;
      AppSnackBar.success(context, 'Configuración guardada');
      Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Error al guardar configuración: $e');
      if (mounted) {
        AppSnackBar.error(context, 'No se pudo guardar la configuración');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  const _SectionTitle('Información personal'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _firstNameController,
                            decoration: const InputDecoration(
                              labelText: 'Nombre',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            textCapitalization: TextCapitalization.words,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'El nombre es requerido'
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.l),
                          TextFormField(
                            controller: _lastNameController,
                            decoration: const InputDecoration(
                              labelText: 'Apellido (opcional)',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            textCapitalization: TextCapitalization.words,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const _SectionTitle('Descanso entre series'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.s,
                            runSpacing: AppSpacing.s,
                            children: [
                              for (final seconds in restPresetsSeconds)
                                ChoiceChip(
                                  label: Text(
                                    DateFormats.countdown(
                                      seconds,
                                    ).replaceFirst(RegExp('^0'), ''),
                                  ),
                                  selected: _restTotalSeconds == seconds,
                                  onSelected: (_) => setState(() {
                                    _restMinutesController.text =
                                        '${seconds ~/ 60}';
                                    _restSecondsController.text =
                                        '${seconds % 60}';
                                  }),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.l),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _NumberField(
                                  controller: _restMinutesController,
                                  label: 'Minutos',
                                  max: 59,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.m),
                              Expanded(
                                child: _NumberField(
                                  controller: _restSecondsController,
                                  label: 'Segundos',
                                  max: 59,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const _SectionTitle('Apariencia'),
                  ListenableBuilder(
                    listenable: widget.themeController,
                    builder: (context, _) => SegmentedButton<AppThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: AppThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined),
                          label: Text('Claro'),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined),
                          label: Text('Oscuro'),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.system,
                          icon: Icon(Icons.brightness_auto_outlined),
                          label: Text('Sistema'),
                        ),
                      ],
                      selected: {widget.themeController.mode},
                      onSelectionChanged: (selection) =>
                          widget.themeController.setMode(selection.first),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Guardar'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.s),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int max;

  const _NumberField({
    required this.controller,
    required this.label,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) return null;
        final n = int.tryParse(value);
        return n == null || n > max ? 'Máximo $max' : null;
      },
    );
  }
}
