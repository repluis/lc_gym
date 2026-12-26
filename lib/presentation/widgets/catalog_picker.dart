import 'package:flutter/material.dart';
import '../../domain/value_objects/text_normalizer.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Elemento que se muestra en el [showCatalogPicker].
class CatalogPickerItem<T> {
  final T value;
  final String title;
  final String? subtitle;
  final bool isCustom;

  /// Claves de los filtros a los que pertenece (p. ej. id de grupo o tipo).
  final Set<String> filterKeys;

  const CatalogPickerItem({
    required this.value,
    required this.title,
    this.subtitle,
    this.isCustom = false,
    this.filterKeys = const {},
  });
}

/// Chip de filtro del [showCatalogPicker].
class CatalogPickerFilter {
  final String key;
  final String label;

  const CatalogPickerFilter(this.key, this.label);
}

/// Resultado: un elemento de la lista o un texto escrito por el usuario.
class CatalogSelection<T> {
  final T? item;
  final String? customText;

  const CatalogSelection.item(T this.item) : customText = null;
  const CatalogSelection.custom(String this.customText) : item = null;

  bool get isCustom => customText != null;
}

/// Hoja inferior con buscador (ignora mayúsculas y tildes), chips de filtro
/// y opción "escribir otro" (PLAN.md §6). Devuelve null si se cierra.
Future<CatalogSelection<T>?> showCatalogPicker<T>(
  BuildContext context, {
  required String title,
  required String searchHint,
  required List<CatalogPickerItem<T>> items,
  List<CatalogPickerFilter> filters = const [],
  String? initialFilter,
  bool allowCustom = true,
  Future<bool> Function(T value)? onDeleteCustom,
}) {
  return showModalBottomSheet<CatalogSelection<T>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _CatalogPickerSheet<T>(
      title: title,
      searchHint: searchHint,
      items: items,
      filters: filters,
      initialFilter: initialFilter,
      allowCustom: allowCustom,
      onDeleteCustom: onDeleteCustom,
    ),
  );
}

class _CatalogPickerSheet<T> extends StatefulWidget {
  final String title;
  final String searchHint;
  final List<CatalogPickerItem<T>> items;
  final List<CatalogPickerFilter> filters;
  final String? initialFilter;
  final bool allowCustom;
  final Future<bool> Function(T value)? onDeleteCustom;

  const _CatalogPickerSheet({
    required this.title,
    required this.searchHint,
    required this.items,
    required this.filters,
    required this.initialFilter,
    required this.allowCustom,
    required this.onDeleteCustom,
  });

  @override
  State<_CatalogPickerSheet<T>> createState() => _CatalogPickerSheetState<T>();
}

class _CatalogPickerSheetState<T> extends State<_CatalogPickerSheet<T>> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  late final List<CatalogPickerItem<T>> _items = List.of(widget.items);
  late String? _filter = widget.initialFilter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<CatalogPickerItem<T>> get _visible => _items.where((item) {
        if (_filter != null && !item.filterKeys.contains(_filter)) return false;
        return TextNormalizer.matches(item.title, _query);
      }).toList();

  bool get _hasExactMatch {
    final key = TextNormalizer.normalize(_query);
    return _items.any((i) => TextNormalizer.normalize(i.title) == key);
  }

  Future<void> _delete(CatalogPickerItem<T> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Quitar de la lista?'),
        content: Text('"${item.title}" ya no aparecerá en las opciones. '
            'Los ejercicios que lo usan no cambian.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: context.colors.onStatus,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final deleted = await widget.onDeleteCustom!(item.value);
    if (deleted && mounted) setState(() => _items.remove(item));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final visible = _visible;
    final query = _query.trim();
    final showCustom = widget.allowCustom && query.isNotEmpty && !_hasExactMatch;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: Text(
              widget.title,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Borrar búsqueda',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _query = value),
              onSubmitted: (_) {
                if (showCustom) {
                  Navigator.of(context).pop(CatalogSelection<T>.custom(query));
                } else if (visible.length == 1) {
                  Navigator.of(context).pop(CatalogSelection<T>.item(visible.single.value));
                }
              },
            ),
          ),
          if (widget.filters.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.m),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                children: [
                  _FilterChip(
                    label: 'Todos',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  for (final f in widget.filters)
                    _FilterChip(
                      label: f.label,
                      selected: _filter == f.key,
                      onTap: () => setState(() => _filter = _filter == f.key ? null : f.key),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                if (showCustom)
                  ListTile(
                    leading: Icon(Icons.add_circle_outline, color: colors.accent),
                    title: Text('Usar "$query"', style: TextStyle(color: colors.accent)),
                    subtitle: const Text('Se guardará para la próxima vez'),
                    onTap: () => Navigator.of(context).pop(CatalogSelection<T>.custom(query)),
                  ),
                for (final item in visible)
                  ListTile(
                    title: Text(item.title),
                    subtitle: item.subtitle == null || item.subtitle!.isEmpty
                        ? (item.isCustom ? const Text('Personalizado') : null)
                        : Text(item.isCustom ? 'Personalizado · ${item.subtitle}' : item.subtitle!),
                    trailing: item.isCustom && widget.onDeleteCustom != null
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: 'Quitar de la lista',
                            onPressed: () => _delete(item),
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(CatalogSelection<T>.item(item.value)),
                  ),
                if (visible.isEmpty && !showCustom)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      'Sin resultados',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ),
                if (widget.allowCustom && query.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    child: TextButton.icon(
                      onPressed: () => _searchFocus.requestFocus(),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('¿No está en la lista? Escríbelo en el buscador'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.s),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
