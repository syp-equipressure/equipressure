import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:reiterappfrontend/models/device.dart';
import 'package:reiterappfrontend/models/user_data.dart';
import 'package:reiterappfrontend/screens/horses/horses_screen.dart';
import 'package:reiterappfrontend/screens/onboarding/auth_gate.dart';
import 'package:reiterappfrontend/screens/profil/devices_screen.dart';
import 'package:reiterappfrontend/screens/profil/personal_data_screen.dart';
import 'package:reiterappfrontend/services/auth_service.dart';
import 'package:reiterappfrontend/services/backend_person_context_service.dart';
import 'package:reiterappfrontend/services/person_service.dart';
import 'package:reiterappfrontend/services/push_service.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';
import 'package:reiterappfrontend/widgets/grouped_list.dart';
import 'package:reiterappfrontend/widgets/profile_avatar.dart';

/// Profil der Reiterin bzw. des Reiters: lädt die Daten und zeigt sie mit [ProfilView] an.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  String? _personId;
  UserData? _userData;
  List<Device>? _devices;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final personId = await BackendPersonContextService.loadPersonId();
      if (!mounted) return;
      setState(() {
        _personId = personId;
        _loading = personId != null;
      });
      if (personId != null) await _loadPerson(personId);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Dein Profil konnte nicht geladen werden.';
        _loading = false;
      });
    }
  }

  Future<void> _loadPerson(String personId, {bool showSpinner = true}) async {
    setState(() {
      _personId = personId;
      if (showSpinner) _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<Object>([
        PersonService.loadUserData(personId),
        PersonService.loadDevices(personId),
      ]);
      if (!mounted) return;
      setState(() {
        _userData = results[0] as UserData;
        _devices = results[1] as List<Device>;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Dein Profil konnte nicht geladen werden. Prüfe die Internetverbindung und versuche es erneut.';
        _loading = false;
      });
    }
  }

  /// Fragt nach, meldet ab und startet wieder beim Login
  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abmelden?'),
        content: const Text('Du kannst dich jederzeit wieder anmelden.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Abmelden'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await PushService().stop();
    await AuthService().logout();
    await BackendPersonContextService.clearPersonId();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthGate()), (_) => false);
  }

  Future<void> _openPersonalData(UserData userData) async {
    await Navigator.push(context, MaterialPageRoute(builder: (context) => PersonalDataScreen(userData: userData)));
    // Name und Profilbild können sich geändert haben
    if (mounted && _personId != null) await _loadPerson(_personId!, showSpinner: false);
  }

  @override
  Widget build(BuildContext context) {
    final userData = _userData;
    final devices = _devices;
    return ProfilView(
      loading: _loading,
      error: _error ?? (_loading || (userData != null && devices != null) ? null : 'Dein Profil ist unvollständig.'),
      userData: userData,
      devices: devices,
      onRefresh: _personId == null ? null : () => _loadPerson(_personId!, showSpinner: false),
      onPersonalData: userData == null ? null : () => _openPersonalData(userData),
      onDevices: devices == null || _personId == null
          ? null
          : () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DevicesScreen(devices: devices, ownerId: _personId!),
              ),
            ),
      onHorses: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HorsesScreen())),
      onLogout: _confirmLogout,
    );
  }
}

/// Aussehen des Profils im Stil der App. Enthält keine Logik, damit es auch ohne Backend angezeigt werden kann.
class ProfilView extends StatelessWidget {
  final bool loading;
  final String? error;
  final UserData? userData;
  final List<Device>? devices;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onPersonalData;
  final VoidCallback? onDevices;
  final VoidCallback onHorses;
  final VoidCallback onLogout;

  const ProfilView({
    super.key,
    required this.loading,
    required this.error,
    required this.userData,
    required this.devices,
    required this.onRefresh,
    required this.onPersonalData,
    required this.onDevices,
    required this.onHorses,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final data = userData;
    final deviceList = devices;
    final ready = !loading && error == null && data != null && deviceList != null;
    return GroupedPage(
      title: 'Profil',
      bottomBar: ready
          ? GroupedBottomBar(
              child: OutlinedButton.icon(
                onPressed: onLogout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.35)),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Abmelden', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            )
          : null,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : !ready
          ? _ErrorState(message: error ?? 'Dein Profil ist unvollständig.', onRetry: onRefresh, onLogout: onLogout)
          : RefreshIndicator(
              onRefresh: onRefresh ?? () async {},
              child: ListView(
                padding: const EdgeInsets.only(top: 16),
                children: [
                  _ProfileHeader(userData: data),
                  GroupedSection(
                    children: [
                      GroupedRow(
                        icon: Icons.person_outline,
                        title: 'Persönliche Daten',
                        subtitle: 'Name, Adresse, Größe und Gewicht',
                        onTap: onPersonalData ?? () {},
                      ),
                      GroupedRow(
                        icon: Icons.sensors,
                        title: 'Messgeräte',
                        subtitle: deviceList.length == 1 ? '1 Gerät' : '${deviceList.length} Geräte',
                        onTap: onDevices ?? () {},
                      ),
                      GroupedRow(
                        icon: FontAwesomeIcons.horseHead,
                        title: 'Meine Pferde',
                        subtitle: 'Pferde und Messverläufe',
                        onTap: onHorses,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

/// Weiße Karte mit Profilbild, Name und E-Mail
class _ProfileHeader extends StatelessWidget {
  final UserData userData;

  const _ProfileHeader({required this.userData});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSoft),
        ),
        child: Column(
          children: [
            ProfileAvatar(name: userData.name, imageUrl: userData.imageUrl, size: 88),
            const SizedBox(height: 14),
            Text(
              userData.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.textStrong,
              ),
            ),
            if (userData.email.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                userData.email,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textSoft),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Fehler beim Laden: was passiert ist und was man tun kann
class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function()? onRetry;
  final VoidCallback onLogout;

  const _ErrorState({required this.message, required this.onRetry, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 44, color: AppColors.textMuted),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.4, color: AppColors.textSoft),
            ),
            const SizedBox(height: 20),
            if (onRetry != null) ElevatedButton(onPressed: onRetry, child: const Text('Erneut laden')),
            TextButton(
              onPressed: onLogout,
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Abmelden'),
            ),
          ],
        ),
      ),
    );
  }
}
