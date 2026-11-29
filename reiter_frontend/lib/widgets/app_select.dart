import 'package:flutter/material.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';

// Auswahl in der ganzen App: ein Feld bzw. Filter-Chip, das beim Antippen eine Liste von unten öffnet.
// Ersetzt die verschiedenen Dropdowns, damit jede Auswahl gleich aussieht und sich gleich bedienen lässt.

/// Ein Eintrag zur Auswahl
class SelectOption<T> {
  final T value;
  final String label;

  /// Zweite Zeile in der Liste, z. B. eine Gerätenummer
  final String? subtitle;

  /// Nicht wählbare Einträge werden grau angezeigt, [subtitle] sagt dann am besten warum
  final bool enabled;

  const SelectOption({required this.value, required this.label, this.subtitle, this.enabled = true});
}

/// Öffnet die Liste von unten. Gibt den gewählten Eintrag zurück, null wenn nichts gewählt wurde.
/// "Hinzufügen" und der Stift schließen die Liste und rufen danach [onAddNew] bzw. [onEdit] auf.
Future<SelectOption<T>?> showSelectSheet<T>(
  BuildContext context, {
  required String title,
  required List<SelectOption<T>> options,
  required T? selected,
  bool Function(T a, T b)? isSame,
  String? addNewText,
  VoidCallback? onAddNew,
  ValueChanged<T>? onEdit,
  bool Function(T value)? canEdit,
}) async {
  bool same(T a, T? b) => b != null && (isSame?.call(a, b) ?? a == b);
  VoidCallback? afterClose;

  final result = await showModalBottomSheet<SelectOption<T>>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textStrong),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                for (final option in options)
                  _SelectRow<T>(
                    option: option,
                    selected: option.value == null ? selected == null : same(option.value, selected),
                    onTap: () => Navigator.pop(context, option),
                    onEdit: onEdit != null && option.value != null && (canEdit?.call(option.value) ?? true)
                        ? () {
                            afterClose = () => onEdit(option.value);
                            Navigator.pop(context);
                          }
                        : null,
                  ),
                if (onAddNew != null) ...[
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                    title: Text(
                      addNewText ?? 'Neu hinzufügen',
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                    onTap: () {
                      afterClose = onAddNew;
                      Navigator.pop(context);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
  afterClose?.call();
  return result;
}

/// Ein Eintrag in der Liste: gewählt mit violettem Haken, auf Wunsch mit Stift zum Bearbeiten
class _SelectRow<T> extends StatelessWidget {
  final SelectOption<T> option;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  const _SelectRow({required this.option, required this.selected, required this.onTap, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final color = !option.enabled ? AppColors.textMuted : (selected ? AppColors.primaryDark : AppColors.textStrong);
    return InkWell(
      onTap: option.enabled ? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        color: selected ? AppColors.purple50 : null,
        padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: color,
                    ),
                  ),
                  if (option.subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        option.subtitle!,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSoft),
                      ),
                    ),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check_rounded, color: AppColors.primary, size: 22),
            if (onEdit != null)
              IconButton(
                tooltip: '${option.label} bearbeiten',
                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textSoft),
                onPressed: onEdit,
              ),
            if (!selected && onEdit == null) const SizedBox(width: 22),
          ],
        ),
      ),
    );
  }
}

/// Auswahlfeld wie ein Eingabefeld der App: Bezeichnung darüber, Auswahl im Feld, Pfeil rechts.
class SelectField<T> extends StatelessWidget {
  /// Bezeichnung über dem Feld, auch Titel der Liste
  final String label;
  final T? value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String placeholder;
  final bool enabled;

  /// Vergleicht zwei Einträge, z. B. über eine ID statt über das Objekt
  final bool Function(T a, T b)? isSame;
  final String? addNewText;
  final VoidCallback? onAddNew;
  final ValueChanged<T>? onEdit;
  final bool Function(T value)? canEdit;

  /// Ohne Bezeichnung darüber, z. B. in einer schon beschrifteten Zeile
  final bool showLabel;

  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = 'Bitte wählen',
    this.enabled = true,
    this.isSame,
    this.addNewText,
    this.onAddNew,
    this.onEdit,
    this.canEdit,
    this.showLabel = true,
  });

  SelectOption<T>? get _selectedOption {
    final current = value;
    if (current == null) return null;
    for (final option in options) {
      if (isSame?.call(option.value, current) ?? option.value == current) return option;
    }
    return null;
  }

  Future<void> _open(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final option = await showSelectSheet<T>(
      context,
      title: label,
      options: options,
      selected: value,
      isSame: isSame,
      addNewText: addNewText,
      onAddNew: onAddNew,
      onEdit: onEdit,
      canEdit: canEdit,
    );
    if (option != null) onChanged(option.value);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedOption;
    final field = Material(
      color: enabled ? AppColors.surface : AppColors.bgPanel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: enabled ? AppColors.border : AppColors.borderSoft),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? () => _open(context) : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selected?.label ?? placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected == null ? FontWeight.w400 : FontWeight.w500,
                    color: selected == null || !enabled ? AppColors.textMuted : AppColors.textStrong,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 24,
                color: enabled ? AppColors.textSoft : AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
    if (!showLabel) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSoft)),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}

/// Filter als Chip: zeigt die Bezeichnung, nach der Auswahl hell violett mit dem gewählten Wert.
/// Mit [allLabel] steht "Alle" ganz oben in der Liste und hebt den Filter wieder auf.
class FilterSelectChip<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<SelectOption<T>> options;
  final ValueChanged<T?> onChanged;

  /// Eintrag zum Aufheben des Filters, null wenn immer etwas gewählt sein muss (z. B. eine Ansicht)
  final String? allLabel;

  const FilterSelectChip({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.allLabel = 'Alle',
  });

  Future<void> _open(BuildContext context) async {
    final option = await showSelectSheet<T?>(
      context,
      title: label,
      options: [
        if (allLabel != null) SelectOption<T?>(value: null, label: allLabel!),
        for (final option in options)
          SelectOption<T?>(
            value: option.value,
            label: option.label,
            subtitle: option.subtitle,
            enabled: option.enabled,
          ),
      ],
      selected: value,
    );
    if (option != null) onChanged(option.value);
  }

  @override
  Widget build(BuildContext context) {
    String? selectedLabel;
    for (final option in options) {
      if (value != null && option.value == value) selectedLabel = option.label;
    }
    // ein gewählter Filter fällt auf, eine Pflicht-Auswahl ohne "Alle" bleibt ruhig
    final active = selectedLabel != null && allLabel != null;
    final foreground = active ? AppColors.purple700 : AppColors.text;
    return Material(
      color: active ? AppColors.purple50 : AppColors.surface,
      shape: StadiumBorder(side: BorderSide(color: active ? AppColors.purple300 : AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: selectedLabel == null ? label : '$label: '),
                    if (selectedLabel != null)
                      TextSpan(text: selectedLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                style: TextStyle(fontSize: 14, color: foreground),
              ),
              const SizedBox(width: 2),
              Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
