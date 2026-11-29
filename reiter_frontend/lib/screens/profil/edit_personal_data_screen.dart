import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reiterappfrontend/models/user_data.dart';
import 'package:reiterappfrontend/services/person_service.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';
import 'package:reiterappfrontend/widgets/grouped_list.dart';
import 'package:reiterappfrontend/widgets/profile_avatar.dart';

/// Ändert die persönlichen Daten und das Profilbild. Die E-Mail ist zugleich der Login
/// in Keycloak und kann daher hier nicht geändert werden.
class EditPersonalDataScreen extends StatefulWidget {
  final UserData userData;

  const EditPersonalDataScreen({super.key, required this.userData});

  @override
  State<EditPersonalDataScreen> createState() => _EditPersonalDataScreenState();
}

class _EditPersonalDataScreenState extends State<EditPersonalDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _street;
  late final TextEditingController _postalCode;
  late final TextEditingController _city;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _birthDate;

  /// Geburtsdatum im Format YYYY-MM-DD
  late String _dateOfBirth;

  File? _selectedImage;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.userData;
    _firstName = TextEditingController(text: data.firstName);
    _lastName = TextEditingController(text: data.lastName);
    _street = TextEditingController(text: data.street);
    _postalCode = TextEditingController(text: data.postalCode);
    _city = TextEditingController(text: data.city);
    _height = TextEditingController(text: data.heightCm);
    _weight = TextEditingController(text: data.weightKg);
    _dateOfBirth = data.dateOfBirth.split('T').first;
    _birthDate = TextEditingController(text: _formatDate(_dateOfBirth));
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _street.dispose();
    _postalCode.dispose();
    _city.dispose();
    _height.dispose();
    _weight.dispose();
    _birthDate.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (image != null) setState(() => _selectedImage = File(image.path));
  }

  static String _formatDate(String isoDate) {
    final parts = isoDate.split('-');
    return parts.length == 3 ? '${parts[2]}.${parts[1]}.${parts[0]}' : '';
  }

  /// Datumsrad wie auf dem iPhone, übernommen wird beim Drehen
  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final latest = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    var initial = DateTime.tryParse(_dateOfBirth) ?? DateTime(now.year - 20);
    if (initial.isAfter(latest)) initial = latest;

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: AppColors.surface,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: NavBarTextButton(label: 'Fertig', bold: true, onPressed: () => Navigator.pop(context)),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  dateOrder: DatePickerDateOrder.dmy,
                  initialDateTime: initial,
                  minimumDate: DateTime(1900),
                  maximumDate: latest,
                  onDateTimeChanged: _setBirthDate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setBirthDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    setState(() {
      _dateOfBirth = '${date.year}-$month-$day';
      _birthDate.text = _formatDate(_dateOfBirth);
    });
  }

  static double? _parseNumber(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  static String? _required(String? value) => value == null || value.trim().isEmpty ? 'Bitte ausfüllen' : null;

  static String? _positiveNumber(String? value) {
    final number = _parseNumber(value ?? '');
    return number == null || number <= 0 ? 'Gib eine Zahl größer als 0 ein' : null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_dateOfBirth.isEmpty) {
      await showErrorAlert(
        context,
        title: 'Geburtstag fehlt',
        message: 'Tippe auf „Geburtstag“ und wähle dein Datum aus.',
      );
      return;
    }

    setState(() => _saving = true);
    final personId = widget.userData.id;
    try {
      await PersonService.updatePerson(personId, {
        'firstName': _firstName.text.trim(),
        'lastName': _lastName.text.trim(),
        'height': _parseNumber(_height.text),
        'weight': _parseNumber(_weight.text),
        'dateOfBirth': _dateOfBirth,
        'address': {
          'addressName': _street.text.trim().isEmpty ? null : _street.text.trim(),
          'cityName': _city.text.trim(),
          'plz': _postalCode.text.trim(),
        },
      });
      if (_selectedImage != null) {
        await PersonService.uploadImage(personId, _selectedImage!);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showErrorAlert(
        context,
        title: 'Nicht gespeichert',
        message:
            'Deine Änderungen konnten nicht gespeichert werden. Prüfe die Internetverbindung und tippe noch einmal auf „Fertig“.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GroupedPage(
      title: 'Persönliche Daten',
      leading: NavBarTextButton(label: 'Abbrechen', onPressed: _saving ? null : () => Navigator.pop(context)),
      trailing: _saving
          ? const Padding(padding: EdgeInsets.only(right: 8), child: CupertinoActivityIndicator())
          : NavBarTextButton(label: 'Fertig', bold: true, onPressed: _save),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(top: 24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            _buildPhoto(),
            GroupedSection(
              dividerIndent: 16,
              children: [
                GroupedTextFieldRow(label: 'Vorname', controller: _firstName, validator: _required),
                GroupedTextFieldRow(label: 'Nachname', controller: _lastName, validator: _required),
                GroupedRow(
                  title: 'Geburtstag',
                  isField: true,
                  value: _birthDate.text.isEmpty ? 'Auswählen' : _birthDate.text,
                  showChevron: false,
                  onTap: _saving ? null : _pickBirthDate,
                ),
              ],
            ),
            GroupedSection(
              header: 'Adresse',
              dividerIndent: 16,
              children: [
                GroupedTextFieldRow(label: 'Straße', controller: _street, placeholder: 'Straße und Nr. (optional)'),
                GroupedTextFieldRow(
                  label: 'PLZ',
                  controller: _postalCode,
                  validator: _required,
                  keyboardType: TextInputType.number,
                ),
                GroupedTextFieldRow(label: 'Ort', controller: _city, validator: _required),
              ],
            ),
            GroupedSection(
              header: 'Für die Messung',
              dividerIndent: 16,
              children: [
                GroupedTextFieldRow(
                  label: 'Größe',
                  controller: _height,
                  validator: _positiveNumber,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  suffix: 'cm',
                ),
                GroupedTextFieldRow(
                  label: 'Gewicht',
                  controller: _weight,
                  validator: _positiveNumber,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  suffix: 'kg',
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Profilbild mit "Foto ändern" darunter, wie beim Bearbeiten eines Kontakts
  Widget _buildPhoto() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          GestureDetector(
            onTap: _saving ? null : _pickImage,
            child: _selectedImage != null
                ? ClipOval(child: Image.file(_selectedImage!, width: 96, height: 96, fit: BoxFit.cover))
                : ProfileAvatar(name: widget.userData.name, imageUrl: widget.userData.imageUrl),
          ),
          CupertinoButton(
            onPressed: _saving ? null : _pickImage,
            child: Text(
              _selectedImage != null || widget.userData.imageUrl.isNotEmpty ? 'Foto ändern' : 'Foto hinzufügen',
              style: const TextStyle(fontSize: 15, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
