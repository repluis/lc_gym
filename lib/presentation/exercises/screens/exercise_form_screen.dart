import 'package:flutter/material.dart';
import '../../../application/usecases/catalog/add_custom_equipment_usecase.dart';
import '../../../application/usecases/catalog/add_custom_exercise_template_usecase.dart';
import '../../../application/usecases/catalog/add_custom_muscle_group_usecase.dart';
import '../../../application/usecases/catalog/delete_custom_catalog_item_usecase.dart';
import '../../../application/usecases/catalog/get_catalog_usecase.dart';
import '../../../application/usecases/create_exercise_usecase.dart';
import '../../../application/usecases/get_exercise_schedule_days_usecase.dart';
import '../../../application/usecases/set_exercise_schedule_days_usecase.dart';
import '../../../application/usecases/update_exercise_usecase.dart';
import '../../../domain/entities/equipment.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/exercise_template.dart';
import '../../../domain/value_objects/catalog.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/catalog_labels.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/catalog_picker.dart';
import '../../widgets/picker_field.dart';
import '../../widgets/weekday_selector.dart';

/// Casos de uso que necesita el formulario de ejercicio.
class ExerciseFormUseCases {
  final GetCatalogUseCase getCatalog;
  final AddCustomMuscleGroupUseCase addCustomMuscleGroup;
  final AddCustomEquipmentUseCase addCustomEquipment;
  final AddCustomExerciseTemplateUseCase addCustomExerciseTemplate;
  final DeleteCustomCatalogItemUseCase deleteCustomCatalogItem;
  final CreateExerciseUseCase createExercise;
  final UpdateExerciseUseCase updateExercise;
  final GetExerciseScheduleDaysUseCase getExerciseScheduleDays;
  final SetExerciseScheduleDaysUseCase setExerciseScheduleDays;

  const ExerciseFormUseCases({
    required this.getCatalog,
    required this.addCustomMuscleGroup,
    required this.addCustomEquipment,
    required this.addCustomExerciseTemplate,
    required this.deleteCustomCatalogItem,
    required this.createExercise,
    required this.updateExercise,
    required this.getExerciseScheduleDays,
    required this.setExerciseScheduleDays,
  });
}

/// Crear o editar un ejercicio (PLAN.md §6.1):
/// 1. ¿Qué ejercicio? (catálogo o escribir otro)
/// 2. Grupo muscular y máquina/equipo (se autocompletan desde el catálogo)
/// 3. Opcionales: rango de reps, peso inicial, meta y días de la semana.
/// Devuelve `true` al guardar.
class ExerciseFormScreen extends StatefulWidget {
  final String userId;
  final ExerciseFormUseCases useCases;

  /// null = crear; si viene, se edita.
  final Exercise? exercise;

  const ExerciseFormScreen({
    super.key,
    required this.userId,
    required this.useCases,
    this.exercise,
  });

  @override
  State<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

class _ExerciseFormScreenState extends State<ExerciseFormScreen> {
  ExerciseFormUseCases get _uc => widget.useCases;
  bool get _isEditing => widget.exercise != null;

  final _formKey = GlobalKey<FormState>();
  final _minRepsController = TextEditingController();
  final _maxRepsController = TextEditingController();
  final _initialWeightController = TextEditingController();
  late final _goalController =
      TextEditingController(text: _formatNumber(widget.exercise?.goal));

  Catalog _catalog = Catalog.empty;
  bool _isLoading = true;
  bool _isSaving = false;

  late String _name = widget.exercise?.name ?? '';
  late String? _templateId = widget.exercise?.templateId;
  late String? _muscleGroupId = widget.exercise?.muscleGroupId;
  late String? _equipmentId = widget.exercise?.equipmentId;
  (int, int)? _repPreset;
  bool _customReps = false;
  Set<int> _days = {};
  bool _showNameError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _minRepsController.dispose();
    _maxRepsController.dispose();
    _initialWeightController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final catalog = await _uc.getCatalog.execute();
      final exercise = widget.exercise;
      final days = exercise == null
          ? <int>{}
          : await _uc.getExerciseScheduleDays.execute(
              userId: widget.userId,
              exerciseId: exercise.id,
            );
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _days = days;
      });
    } catch (e) {
      debugPrint('Error al cargar catálogo: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo cargar el catálogo');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reloadCatalog() async {
    final catalog = await _uc.getCatalog.execute();
    if (mounted) setState(() => _catalog = catalog);
  }

  // ---------- Paso 1: ejercicio ----------

  Future<void> _pickExercise() async {
    final templates = _catalog.templates;
    final selection = await showCatalogPicker<ExerciseTemplate>(
      context,
      title: '¿Qué ejercicio?',
      searchHint: 'Buscar ejercicio...',
      initialFilter: _muscleGroupId,
      filters: [
        for (final g in _catalog.muscleGroups)
          if (templates.any((t) => t.muscleGroupId == g.id)) CatalogPickerFilter(g.id, g.name),
      ],
      items: [
        for (final t in templates)
          CatalogPickerItem(
            value: t,
            title: t.name,
            subtitle: _catalog.describe(muscleGroupId: t.muscleGroupId, equipmentId: t.equipmentId),
            isCustom: t.isCustom,
            filterKeys: {?t.muscleGroupId},
          ),
      ],
      onDeleteCustom: (t) => _uc.deleteCustomCatalogItem.execute(CatalogItemKind.template, t.id),
    );
    if (selection == null || !mounted) return;

    setState(() {
      _showNameError = false;
      final template = selection.item;
      if (template != null) {
        _name = template.name;
        _templateId = template.id;
        _muscleGroupId = template.muscleGroupId ?? _muscleGroupId;
        _equipmentId = template.equipmentId ?? _equipmentId;
      } else {
        _name = selection.customText!;
        _templateId = null;
      }
    });
  }

  // ---------- Paso 2: grupo muscular y equipo ----------

  Future<void> _addCustomGroup() async {
    final name = await _askText(title: 'Otro grupo muscular', label: 'Nombre del grupo');
    if (name == null) return;
    final group = await _uc.addCustomMuscleGroup.execute(name);
    await _reloadCatalog();
    if (mounted) setState(() => _muscleGroupId = group.id);
  }

  Future<void> _pickEquipment() async {
    // Los equipos del grupo elegido aparecen primero.
    final sorted = List.of(_catalog.equipment)
      ..sort((a, b) {
        final aMatch = a.muscleGroupId == _muscleGroupId ? 0 : 1;
        final bMatch = b.muscleGroupId == _muscleGroupId ? 0 : 1;
        return aMatch.compareTo(bMatch);
      });

    final selection = await showCatalogPicker<Equipment>(
      context,
      title: 'Máquina o equipo',
      searchHint: 'Buscar máquina...',
      filters: [
        for (final type in EquipmentType.values) CatalogPickerFilter(type.storage, type.label),
      ],
      items: [
        for (final e in sorted)
          CatalogPickerItem(
            value: e,
            title: e.name,
            subtitle: [
              e.type.label,
              if (e.muscleGroupId == _muscleGroupId && _muscleGroupId != null) 'Sugerido',
            ].join(' · '),
            isCustom: e.isCustom,
            filterKeys: {e.type.storage},
          ),
      ],
      onDeleteCustom: (e) => _uc.deleteCustomCatalogItem.execute(CatalogItemKind.equipment, e.id),
    );
    if (selection == null || !mounted) return;

    if (selection.isCustom) {
      final equipment = await _uc.addCustomEquipment.execute(
        selection.customText!,
        muscleGroupId: _muscleGroupId,
      );
      await _reloadCatalog();
      if (mounted) setState(() => _equipmentId = equipment.id);
    } else {
      setState(() => _equipmentId = selection.item!.id);
    }
  }

  // ---------- Guardar ----------

  Future<void> _save() async {
    final nameOk = _name.trim().isNotEmpty;
    setState(() => _showNameError = !nameOk);
    if (!_formKey.currentState!.validate() || !nameOk) return;

    setState(() => _isSaving = true);
    try {
      // Un nombre escrito a mano se guarda en el catálogo para la próxima vez.
      var templateId = _templateId;
      if (templateId == null) {
        final template = await _uc.addCustomExerciseTemplate.execute(
          _name,
          muscleGroupId: _muscleGroupId,
          equipmentId: _equipmentId,
        );
        templateId = template.id;
      }

      final goal = _parseDouble(_goalController.text);
      final String exerciseId;
      final original = widget.exercise;
      if (original == null) {
        final (minReps, maxReps) = _repsRange();
        exerciseId = await _uc.createExercise.execute(
          name: _name,
          minRepetitions: minReps,
          maxRepetitions: maxReps,
          initialWeight: _parseDouble(_initialWeightController.text),
          goal: goal,
          muscleGroupId: _muscleGroupId,
          equipmentId: _equipmentId,
          templateId: templateId,
        );
      } else {
        exerciseId = original.id;
        await _uc.updateExercise.execute(original.copyWith(
          name: _name,
          templateId: templateId,
          clearGoal: true,
          goal: goal,
          clearMuscleGroup: true,
          muscleGroupId: _muscleGroupId,
          clearEquipment: true,
          equipmentId: _equipmentId,
        ));
      }

      await _uc.setExerciseScheduleDays.execute(
        userId: widget.userId,
        exerciseId: exerciseId,
        days: _days,
      );

      if (!mounted) return;
      AppSnackBar.success(context, _isEditing ? 'Ejercicio actualizado' : 'Ejercicio creado');
      Navigator.of(context).pop(true);
    } on DuplicateExerciseNameException catch (e) {
      if (mounted) AppSnackBar.warning(context, '${e.toString()}. Usa otro nombre.');
    } catch (e) {
      debugPrint('Error al guardar ejercicio: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo guardar el ejercicio');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  (int?, int?) _repsRange() {
    if (_customReps) {
      return (int.tryParse(_minRepsController.text), int.tryParse(_maxRepsController.text));
    }
    final preset = _repPreset;
    return preset == null ? (null, null) : (preset.$1, preset.$2);
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar ejercicio' : 'Nuevo ejercicio')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s,
                  AppSpacing.screen,
                  AppSpacing.xxl,
                ),
                children: [
                  const _StepTitle(number: 1, text: '¿Qué ejercicio?'),
                  PickerField(
                    label: 'Ejercicio',
                    value: _name,
                    hint: 'Elegir del catálogo o escribir',
                    icon: Icons.fitness_center,
                    errorText: _showNameError ? 'Elige o escribe un ejercicio' : null,
                    onTap: _pickExercise,
                  ),
                  const _StepTitle(number: 2, text: 'Grupo muscular y máquina'),
                  _MuscleGroupChips(
                    catalog: _catalog,
                    selectedId: _muscleGroupId,
                    onSelected: (id) => setState(() => _muscleGroupId = id),
                    onAddCustom: _addCustomGroup,
                  ),
                  const SizedBox(height: AppSpacing.l),
                  PickerField(
                    label: 'Máquina o equipo',
                    value: _catalog.equipmentById(_equipmentId)?.name,
                    hint: 'Opcional',
                    icon: Icons.precision_manufacturing_outlined,
                    onTap: _pickEquipment,
                    onClear: () => setState(() => _equipmentId = null),
                  ),
                  const _StepTitle(number: 3, text: 'Opcionales'),
                  if (!_isEditing) ...[
                    _buildRepsSection(context),
                    const SizedBox(height: AppSpacing.l),
                    TextFormField(
                      controller: _initialWeightController,
                      decoration: const InputDecoration(
                        labelText: 'Peso inicial (kg)',
                        prefixIcon: Icon(Icons.scale_outlined),
                        helperText: 'Si lo dejas vacío se toma de tu primera serie',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: _optionalPositive,
                    ),
                    const SizedBox(height: AppSpacing.l),
                  ],
                  TextFormField(
                    controller: _goalController,
                    decoration: const InputDecoration(
                      labelText: 'Meta de peso (kg)',
                      prefixIcon: Icon(Icons.flag_outlined),
                      helperText: 'El peso que quieres alcanzar',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: _optionalPositive,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Días en que lo haces', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.s),
                  WeekdaySelector(
                    selected: _days,
                    highlightDay: DateTime.now().weekday,
                    onChanged: (days) => setState(() => _days = days),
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
                        : Text(_isEditing ? 'Guardar cambios' : 'Crear ejercicio'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildRepsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rango de repeticiones', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            for (final preset in repRangePresets)
              ChoiceChip(
                label: Text('${preset.$1}–${preset.$2}'),
                selected: !_customReps && _repPreset == preset,
                onSelected: (selected) => setState(() {
                  _customReps = false;
                  _repPreset = selected ? preset : null;
                }),
              ),
            ChoiceChip(
              label: const Text('Otro'),
              selected: _customReps,
              onSelected: (selected) => setState(() {
                _customReps = selected;
                _repPreset = null;
              }),
            ),
          ],
        ),
        if (_customReps) ...[
          const SizedBox(height: AppSpacing.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _minRepsController,
                  decoration: const InputDecoration(labelText: 'Mín.'),
                  keyboardType: TextInputType.number,
                  validator: _optionalPositiveInt,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: TextFormField(
                  controller: _maxRepsController,
                  decoration: const InputDecoration(labelText: 'Máx.'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final error = _optionalPositiveInt(value);
                    if (error != null) return error;
                    final min = int.tryParse(_minRepsController.text);
                    final max = int.tryParse(value ?? '');
                    return min != null && max != null && max < min ? 'Debe ser ≥ mín.' : null;
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<String?> _askText({required String title, required String label}) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: label),
          onSubmitted: (v) => Navigator.of(context).pop(v.trim().isEmpty ? null : v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final v = controller.text.trim();
              Navigator.of(context).pop(v.isEmpty ? null : v);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}

double? _parseDouble(String text) {
  final t = text.trim();
  return t.isEmpty ? null : double.tryParse(t.replaceAll(',', '.'));
}

String _formatNumber(double? value) {
  if (value == null) return '';
  return value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();
}

String? _optionalPositive(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final n = _parseDouble(value);
  return n == null || n <= 0 ? 'Ingresa un número mayor a 0' : null;
}

String? _optionalPositiveInt(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final n = int.tryParse(value.trim());
  return n == null || n <= 0 ? 'Ingresa un número mayor a 0' : null;
}

class _StepTitle extends StatelessWidget {
  final int number;
  final String text;

  const _StepTitle({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.m),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: colors.accentSoft,
            foregroundColor: colors.accent,
            child: Text('$number', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: AppSpacing.s),
          Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _MuscleGroupChips extends StatelessWidget {
  final Catalog catalog;
  final String? selectedId;
  final ValueChanged<String?> onSelected;
  final VoidCallback onAddCustom;

  const _MuscleGroupChips({
    required this.catalog,
    required this.selectedId,
    required this.onSelected,
    required this.onAddCustom,
  });

  @override
  Widget build(BuildContext context) {
    // Grupos base en su orden y luego los personalizados.
    final groups = [
      ...catalog.muscleGroups.where((g) => !g.isCustom),
      ...catalog.muscleGroups.where((g) => g.isCustom),
    ];
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final g in groups)
          ChoiceChip(
            label: Text(g.name),
            selected: g.id == selectedId,
            onSelected: (selected) => onSelected(selected ? g.id : null),
          ),
        ActionChip(
          avatar: const Icon(Icons.add, size: 18),
          label: const Text('Otro'),
          onPressed: onAddCustom,
        ),
      ],
    );
  }
}
