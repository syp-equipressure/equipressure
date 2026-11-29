import 'package:reiterappfrontend/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Filter-Chip für einen Zeitraum (von–bis). Antippen öffnet den Datumsbereich-Wähler,
/// das ✕ setzt den Filter wieder zurück.
class DateRangeFilterChip extends StatelessWidget {
  final String label;
  final DateTimeRange? selectedRange;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTimeRange?> onSelected;

  const DateRangeFilterChip({
    super.key,
    required this.label,
    required this.selectedRange,
    required this.firstDate,
    required this.lastDate,
    required this.onSelected,
  });

  static final DateFormat _format = DateFormat('dd.MM.yyyy');

  Future<void> _pickRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: selectedRange,
      helpText: 'Zeitraum der Messungen',
      saveText: 'Übernehmen',
    );
    if (range != null) onSelected(range);
  }

  @override
  Widget build(BuildContext context) {
    final range = selectedRange;
    final isSelected = range != null;
    final text = range == null
        ? label
        : '${_format.format(range.start)} – ${_format.format(range.end)}';

    // gleiches Aussehen wie die anderen Filter (FilterSelectChip): gewählt hell violett
    final foreground = isSelected ? AppColors.purple700 : AppColors.text;
    return Material(
      color: isSelected ? AppColors.purple50 : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? AppColors.purple300 : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _pickRange(context),
        child: Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: isSelected ? 6 : 10,
            top: 8,
            bottom: 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  color: foreground,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 4),
              if (isSelected)
                InkResponse(
                  radius: 16,
                  onTap: () => onSelected(null),
                  child: Icon(Icons.close, size: 18, color: foreground),
                )
              else
                Icon(Icons.date_range, size: 18, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
