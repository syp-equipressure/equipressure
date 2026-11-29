import 'package:flutter/cupertino.dart';
import 'package:reiterappfrontend/models/user_data.dart';
import 'package:reiterappfrontend/screens/profil/edit_personal_data_screen.dart';
import 'package:reiterappfrontend/services/person_service.dart';
import 'package:reiterappfrontend/widgets/grouped_list.dart';

/// Zeigt die persönlichen Daten zum Ablesen, "Bearbeiten" öffnet das Formular.
class PersonalDataScreen extends StatefulWidget {
  final UserData userData;

  const PersonalDataScreen({super.key, required this.userData});

  @override
  State<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends State<PersonalDataScreen> {
  late UserData userData = widget.userData;

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      // von unten wie ein Formular auf dem iPhone
      CupertinoPageRoute(fullscreenDialog: true, builder: (_) => EditPersonalDataScreen(userData: userData)),
    );
    if (saved != true) return;

    final updated = await PersonService.loadUserData(userData.id);
    if (mounted) setState(() => userData = updated);
  }

  @override
  Widget build(BuildContext context) {
    return PersonalDataView(userData: userData, onEdit: _edit);
  }
}

/// Aussehen der Seite, ohne Logik
class PersonalDataView extends StatelessWidget {
  final UserData userData;
  final VoidCallback onEdit;

  const PersonalDataView({super.key, required this.userData, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return GroupedPage(
      title: 'Persönliche Daten',
      previousPageTitle: 'Profil',
      trailing: NavBarTextButton(label: 'Bearbeiten', onPressed: onEdit),
      body: ListView(
        padding: const EdgeInsets.only(top: 24),
        children: [
          GroupedSection(
            dividerIndent: 16,
            children: [
              GroupedValueRow(label: 'Name', value: userData.name),
              GroupedValueRow(label: 'Geburtstag', value: userData.birthDate),
            ],
          ),
          GroupedSection(
            header: 'Kontakt',
            footer: 'Mit dieser E-Mail-Adresse meldest du dich an. Sie lässt sich hier nicht ändern.',
            dividerIndent: 16,
            children: [
              GroupedValueRow(label: 'E-Mail', value: userData.email),
              GroupedValueRow(label: 'Adresse', value: userData.address.replaceFirst(', ', '\n')),
            ],
          ),
          GroupedSection(
            header: 'Für die Messung',
            footer: 'Größe und Gewicht helfen, den gemessenen Satteldruck richtig einzuordnen.',
            dividerIndent: 16,
            children: [
              GroupedValueRow(label: 'Größe', value: userData.height),
              GroupedValueRow(label: 'Gewicht', value: userData.weight),
            ],
          ),
        ],
      ),
    );
  }
}
