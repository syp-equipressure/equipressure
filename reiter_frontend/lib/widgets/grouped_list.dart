import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';

// Bausteine für Seiten im Stil der iOS-Einstellungen. Sie sehen auf iPhone und Android gleich aus.

/// Schrift der Listenzeilen, wie "Body" in iOS
const TextStyle groupedBodyStyle = TextStyle(fontSize: 17, letterSpacing: -0.4, color: AppColors.textStrong);

/// Grauer Text rechts in einer Zeile, z. B. eine Anzahl oder "Besitzer:in"
const TextStyle groupedValueStyle = TextStyle(fontSize: 17, letterSpacing: -0.4, color: AppColors.textSoft);

/// Bezeichnung eines Werts, grau und kleiner wie im Pferdeprofil, damit der Wert selbst auffällt
const TextStyle groupedLabelStyle = TextStyle(fontSize: 15, letterSpacing: -0.2, color: AppColors.textSoft);

/// Der Wert selbst bzw. die Eingabe: dunkel wie im Pferdeprofil
const TextStyle groupedDataStyle = TextStyle(
  fontSize: 16,
  letterSpacing: -0.3,
  fontWeight: FontWeight.w500,
  color: AppColors.textStrong,
);

/// Höhe der Navigationsleiste, etwas höher als die 44 von iOS, damit Knöpfe und Titel Luft haben
const double _navBarHeight = 52;

/// Seite mit Navigationsleiste im iOS-Stil (kleiner Titel in der Mitte) auf grauem Grund.
class GroupedPage extends StatelessWidget {
  final String title;

  /// Text neben dem Zurück-Pfeil, z. B. der Titel der vorigen Seite
  final String? previousPageTitle;

  /// Ersetzt den Zurück-Knopf, z. B. "Abbrechen"
  final Widget? leading;
  final Widget? trailing;
  final Widget body;

  const GroupedPage({
    super.key,
    required this.title,
    required this.body,
    this.previousPageTitle,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: GroupedNavBar(title: title, previousPageTitle: previousPageTitle, leading: leading, trailing: trailing),
      body: body,
    );
  }
}

/// Navigationsleiste im iOS-Stil mit mehr Abstand: Zurück bzw. Abbrechen links, Titel in der Mitte,
/// Aktion rechts. Der Titel bleibt immer genau in der Mitte und wird bei Platzmangel gekürzt.
class GroupedNavBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final String? previousPageTitle;
  final Widget? leading;
  final Widget? trailing;

  /// Ohne Trennlinie unten, z. B. wenn darunter ein großer Titel folgt
  final bool showBorder;

  const GroupedNavBar({
    super.key,
    this.title,
    this.previousPageTitle,
    this.leading,
    this.trailing,
    this.showBorder = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(_navBarHeight);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final start = leading ?? (canPop ? _BackButton(label: previousPageTitle ?? 'Zurück') : null);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: showBorder ? const Border(bottom: BorderSide(color: AppColors.border, width: 0.5)) : null,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: _navBarHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // links und rechts gleich breit, damit der Titel in der Mitte bleibt
              final sideWidth = constraints.maxWidth * 0.3;
              return Row(
                children: [
                  SizedBox(
                    width: sideWidth,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Align(alignment: Alignment.centerLeft, child: start),
                    ),
                  ),
                  Expanded(
                    child: title == null
                        ? const SizedBox()
                        : Text(
                            title!,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.4,
                              color: AppColors.textStrong,
                            ),
                          ),
                  ),
                  SizedBox(
                    width: sideWidth,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Align(alignment: Alignment.centerRight, child: trailing),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Zurück-Pfeil mit dem Titel der vorigen Seite
class _BackButton extends StatelessWidget {
  final String label;

  const _BackButton({required this.label});

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(44, 44),
      onPressed: () => Navigator.of(context).maybePop(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(CupertinoIcons.chevron_back, size: 24, color: AppColors.primary),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, letterSpacing: -0.4, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Text-Knopf in der Navigationsleiste, z. B. "Bearbeiten" oder "Fertig"
class NavBarTextButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// Fett, für die Hauptaktion wie "Fertig"
  final bool bold;

  const NavBarTextButton({super.key, required this.label, required this.onPressed, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      // Abstand rundherum, damit der Text nicht am Rand oder am Titel klebt
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(44, 44),
      onPressed: onPressed,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 17,
          letterSpacing: -0.4,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          color: onPressed == null ? AppColors.textMuted : AppColors.primary,
        ),
      ),
    );
  }
}

/// Gruppierte Liste wie in den iOS-Einstellungen: weiße, abgerundete Abschnitte auf grauem Grund,
/// Trennlinien beginnen erst beim Text.
class GroupedSection extends StatelessWidget {
  final List<Widget> children;

  /// Kleine Überschrift über dem Abschnitt (optional)
  final String? header;

  /// Erklärender Text unter dem Abschnitt (optional)
  final String? footer;

  /// Wo die Trennlinie beginnt: 60 bei Zeilen mit Symbol, 16 bei Zeilen ohne
  final double dividerIndent;

  const GroupedSection({super.key, required this.children, this.header, this.footer, this.dividerIndent = 60});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(
          Padding(
            padding: EdgeInsets.only(left: dividerIndent),
            child: const Divider(height: 0.5, thickness: 0.5, color: AppColors.border),
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 7),
              child: Text(header!, style: const TextStyle(fontSize: 13, color: AppColors.textSoft)),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColoredBox(
              color: AppColors.surface,
              child: Column(children: rows),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 7, 16, 0),
              child: Text(footer!, style: const TextStyle(fontSize: 13, color: AppColors.textSoft, height: 1.3)),
            ),
        ],
      ),
    );
  }
}

/// Violette Kachel mit weißem Symbol am Anfang einer Zeile
class GroupedIcon extends StatelessWidget {
  final IconData icon;

  const GroupedIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(color: AppColors.purple500, borderRadius: BorderRadius.circular(7)),
      child: Icon(icon, size: 18, color: AppColors.onPrimary),
    );
  }
}

/// Grauer Pfeil am Ende einer Zeile, die eine neue Seite öffnet
class GroupedChevron extends StatelessWidget {
  const GroupedChevron({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(CupertinoIcons.chevron_forward, size: 17, color: AppColors.textMuted.withValues(alpha: 0.6));
  }
}

/// Antippbare Fläche ohne Material-Welle, nur grau beim Drücken wie auf dem iPhone
class _Tappable extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;

  const _Tappable({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return child;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: AppColors.borderSoft,
        child: child,
      ),
    );
  }
}

/// Eine Zeile in einem [GroupedSection]: Symbol oder Bild, Titel mit Untertitel, Wert rechts und Pfeil.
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

  /// Zeile in einem Formular, z. B. "Geburtstag": Titel grau als Bezeichnung, Wert dunkel wie eine Eingabe
  final bool isField;

  const GroupedRow({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.subtitle,
    this.value,
    this.onTap,
    this.showChevron,
    this.isField = false,
  });

  @override
  Widget build(BuildContext context) {
    final start = leading ?? (icon == null ? null : GroupedIcon(icon!));
    return _Tappable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
          child: Row(
            children: [
              if (start != null) ...[start, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: isField ? groupedLabelStyle : groupedBodyStyle),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(fontSize: 15, letterSpacing: -0.2, color: AppColors.textSoft),
                      ),
                    ],
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                Text(value!, style: isField ? groupedDataStyle : groupedValueStyle),
              ],
              if (showChevron ?? onTap != null) ...[const SizedBox(width: 6), const GroupedChevron()],
            ],
          ),
        ),
      ),
    );
  }
}

/// Zeile zum Ablesen: Bezeichnung links, Wert rechts (bei langen Werten auch mehrzeilig).
class GroupedValueRow extends StatelessWidget {
  final String label;
  final String value;

  const GroupedValueRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          // Bezeichnung und Wert auf derselben Grundlinie, auch bei unterschiedlicher Schriftgröße
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(label, style: groupedLabelStyle),
            const SizedBox(width: 16),
            Expanded(
              child: Text(value.isEmpty ? '–' : value, textAlign: TextAlign.right, style: groupedDataStyle),
            ),
          ],
        ),
      ),
    );
  }
}

/// Zeile für eine Aktion, z. B. "Abmelden" oder "Mitglied hinzufügen".
/// Ohne [icon] steht der Text in der Mitte, mit [icon] links wie ein Eintrag.
class GroupedActionRow extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final bool destructive;
  final IconData? icon;

  const GroupedActionRow({super.key, required this.title, required this.onTap, this.destructive = false, this.icon});

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AppColors.textMuted : (destructive ? AppColors.error : AppColors.primary);
    final text = Text(title, style: TextStyle(fontSize: 17, letterSpacing: -0.4, color: color));
    return _Tappable(
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: icon == null
            ? Center(child: text)
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    SizedBox(width: 30, child: Icon(icon, size: 22, color: color)),
                    const SizedBox(width: 14),
                    text,
                  ],
                ),
              ),
      ),
    );
  }
}

/// Eingabezeile wie beim Bearbeiten eines Kontakts: Bezeichnung links, Eingabe rechts daneben.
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
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        // Bezeichnung und Eingabe auf derselben Grundlinie
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(width: 104, child: Text(label, style: groupedLabelStyle)),
          Expanded(
            child: TextFormField(
              controller: controller,
              validator: validator,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              style: groupedDataStyle,
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                hintText: placeholder ?? label,
                hintStyle: const TextStyle(fontSize: 16, letterSpacing: -0.3, color: AppColors.textMuted),
                suffixText: suffix,
                suffixStyle: groupedLabelStyle,
                // ohne Rahmen und Füllung, die Zeile selbst ist das Feld
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                errorStyle: const TextStyle(fontSize: 13, color: AppColors.error, height: 1.1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fragt mit einem iOS-Hinweis nach, bevor etwas Endgültiges passiert. Gibt true zurück, wenn bestätigt.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final confirmed = await showCupertinoDialog<bool>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Zeigt einen Fehler als iOS-Hinweis mit "OK"
Future<void> showErrorAlert(BuildContext context, {required String title, required String message}) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(isDefaultAction: true, onPressed: () => Navigator.pop(context), child: const Text('OK')),
      ],
    ),
  );
}
