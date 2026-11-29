import 'package:flutter/material.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';
import 'package:reiterappfrontend/theme/app_text_styles.dart';

// Bausteine für Listen- und Detailseiten im Stil der App: weiße Karten mit feinem Rand auf grauem
// Grund, wie die Daten im Pferdeprofil.

/// Bezeichnung eines Werts, grau wie im Pferdeprofil
const TextStyle groupedLabelStyle = TextStyle(fontSize: 14, color: AppColors.textSoft);

/// Der Wert selbst, dunkel wie im Pferdeprofil
const TextStyle groupedDataStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textStrong);

/// Titel einer Zeile, die etwas öffnet
const TextStyle groupedTitleStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textStrong);

/// Seite mit der weißen App-Leiste (Titel in der Mitte, Zurück-Pfeil) auf grauem Grund.
class GroupedPage extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final Widget body;

  /// Leiste unten, z. B. mit "Speichern" wie die Knöpfe im Pferdeprofil
  final Widget? bottomBar;
  final Widget? floatingActionButton;

  const GroupedPage({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.bottomBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title), actions: actions),
      body: body,
      bottomNavigationBar: bottomBar,
      floatingActionButton: floatingActionButton,
    );
  }
}

/// Leiste unten mit einem oder zwei Knöpfen, wie "Historie" und "Messung starten" im Pferdeprofil
class GroupedBottomBar extends StatelessWidget {
  final Widget child;

  const GroupedBottomBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// Weiße Karte mit feinem Rand, die Zeilen darin durch Linien getrennt.
class GroupedSection extends StatelessWidget {
  final List<Widget> children;

  /// Kleine graue Überschrift über der Karte (optional)
  final String? header;

  /// Erklärender Text unter der Karte (optional)
  final String? footer;

  /// Wo die Trennlinie beginnt: 64 bei Zeilen mit Symbol, 16 bei Zeilen ohne
  final double dividerIndent;

  const GroupedSection({super.key, required this.children, this.header, this.footer, this.dividerIndent = 64});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(Divider(height: 1, thickness: 1, indent: dividerIndent, color: AppColors.borderSoft));
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(header!, style: AppTextStyles.sectionTitle),
            ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Column(children: rows),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(footer!, style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.textMuted)),
            ),
        ],
      ),
    );
  }
}

/// Hell violette Kachel mit violettem Symbol am Anfang einer Zeile
class GroupedIcon extends StatelessWidget {
  final IconData icon;

  const GroupedIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: AppColors.purple50, borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, size: 19, color: AppColors.primary),
    );
  }
}

/// Eine Zeile in einer [GroupedSection]: Symbol oder Bild, Titel mit Untertitel, Wert rechts und Pfeil.
class GroupedRow extends StatelessWidget {
  final IconData? icon;

  /// Statt [icon], z. B. ein Profilbild
  final Widget? leading;
  final String title;
  final String? subtitle;

  /// Grauer Text vor dem Pfeil, z. B. eine Anzahl
  final String? value;
  final VoidCallback? onTap;

  /// Pfeil am Ende, standardmäßig wenn die Zeile antippbar ist
  final bool? showChevron;

  const GroupedRow({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.subtitle,
    this.value,
    this.onTap,
    this.showChevron,
  });

  @override
  Widget build(BuildContext context) {
    final start = leading ?? (icon == null ? null : GroupedIcon(icon!));
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        child: Row(
          children: [
            if (start != null) ...[start, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: groupedTitleStyle),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: const TextStyle(fontSize: 13, color: AppColors.textSoft)),
                  ],
                ],
              ),
            ),
            if (value != null) ...[const SizedBox(width: 8), Text(value!, style: groupedLabelStyle)],
            if (showChevron ?? onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 22, color: AppColors.textMuted),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

/// Zeile zum Ablesen wie im Pferdeprofil: Bezeichnung grau links, Wert dunkel rechts.
class GroupedValueRow extends StatelessWidget {
  final String label;
  final String value;

  const GroupedValueRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: groupedLabelStyle),
          const SizedBox(width: 16),
          Expanded(
            child: Text(value.isEmpty ? '–' : value, textAlign: TextAlign.right, style: groupedDataStyle),
          ),
        ],
      ),
    );
  }
}

/// Zeile für eine Aktion, z. B. "Mitglied hinzufügen". Mit [icon] links wie ein Eintrag,
/// ohne [icon] in der Mitte.
class GroupedActionRow extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final bool destructive;
  final IconData? icon;

  const GroupedActionRow({super.key, required this.title, required this.onTap, this.destructive = false, this.icon});

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AppColors.textMuted : (destructive ? AppColors.error : AppColors.primary);
    final text = Text(
      title,
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: color),
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: icon == null
              ? Center(child: text)
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      SizedBox(width: 36, child: Icon(icon, size: 22, color: color)),
                      const SizedBox(width: 14),
                      text,
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// Eingabefeld im Stil der App (Rahmen, Bezeichnung im Feld), mit Abstand nach unten.
class GroupedTextFieldRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? placeholder;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  /// Einheit hinter der Eingabe, z. B. "cm"
  final String? suffix;
  final TextInputAction textInputAction;

  const GroupedTextFieldRow({
    super.key,
    required this.label,
    required this.controller,
    this.placeholder,
    this.validator,
    this.keyboardType,
    this.suffix,
    this.textInputAction = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        style: groupedDataStyle,
        decoration: InputDecoration(labelText: label, hintText: placeholder, suffixText: suffix),
      ),
    );
  }
}

/// Fragt nach, bevor etwas Endgültiges passiert. Gibt true zurück, wenn bestätigt.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Zeigt einen Fehler mit "OK"
Future<void> showErrorAlert(BuildContext context, {required String title, required String message}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    ),
  );
}
