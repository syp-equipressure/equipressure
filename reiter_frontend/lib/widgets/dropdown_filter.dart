import 'package:flutter/material.dart';
import 'package:reiterappfrontend/widgets/app_select.dart';

/// Filter-Chip für eine Liste von Texten, z. B. Reiter:in oder Sattel in der Historie.
/// Sieht aus wie alle Filter der App (siehe [FilterSelectChip]), "Alle" hebt den Filter auf.
class DropdownFilterChip extends StatelessWidget {
  final String label;
  final List<String> items;
  final String? selectedItem;
  final Function(String?) onSelected;

  const DropdownFilterChip({
    super.key,
    required this.label,
    required this.items,
    required this.selectedItem,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterSelectChip<String>(
      label: label,
      value: selectedItem,
      options: [for (final item in items) SelectOption(value: item, label: item)],
      onChanged: onSelected,
    );
  }
}
