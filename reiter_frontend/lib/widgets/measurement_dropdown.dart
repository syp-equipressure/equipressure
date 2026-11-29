import 'package:flutter/material.dart';
import 'package:reiterappfrontend/widgets/app_select.dart';

/// Auswahl von Reiter:in, Pferd, Sattel oder Messgerät für eine Messung.
/// Sieht aus wie alle Auswahlfelder der App (siehe [SelectField]) und öffnet die Liste von unten.
class SelectionDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) getItemText;

  /// Eindeutige ID eines Eintrags, damit derselbe Eintrag auch nach dem Neuladen erkannt wird
  final String Function(T) getItemId;
  final ValueChanged<T?> onChanged;
  final bool enabled;
  final VoidCallback? onAddNew;
  final String? addNewText;

  /// Zeigt in der Liste neben jedem Eintrag einen Stift zum Bearbeiten
  final ValueChanged<T>? onEditItem;

  /// Ohne Angabe lässt sich jeder Eintrag bearbeiten
  final bool Function(T item)? canEditItem;

  const SelectionDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.getItemText,
    required this.getItemId,
    required this.onChanged,
    this.enabled = true,
    this.onAddNew,
    this.addNewText,
    this.onEditItem,
    this.canEditItem,
  });

  @override
  Widget build(BuildContext context) {
    return SelectField<T>(
      label: label,
      value: value,
      options: [for (final item in items) SelectOption(value: item, label: getItemText(item))],
      isSame: (a, b) => getItemId(a) == getItemId(b),
      onChanged: onChanged,
      enabled: enabled,
      onAddNew: onAddNew,
      addNewText: addNewText ?? '$label hinzufügen',
      onEdit: onEditItem,
      canEdit: canEditItem,
    );
  }
}
