import 'package:flutter/cupertino.dart';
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
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        message: const Text('Du kannst dich jederzeit wieder anmelden.'),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Abmelden'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Abbrechen'),
        ),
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
    await Navigator.push(context, CupertinoPageRoute(builder: (context) => PersonalDataScreen(userData: userData)));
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
              CupertinoPageRoute(
                builder: (context) => DevicesScreen(devices: devices, ownerId: _personId!),
              ),
            ),
      onHorses: () => Navigator.push(context, CupertinoPageRoute(builder: (context) => const HorsesScreen())),
      onLogout: _confirmLogout,
    );
  }
}

/// Aussehen des Profils, angelehnt an die iOS-Einstellungen: großer Titel, Profilbild mit Name und
/// gruppierte Liste. Enthält keine Logik, damit es auch ohne Backend angezeigt werden kann.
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
    return Scaffold(
      backgroundColor: AppColors.background,
      // dieselbe Leiste wie auf den Unterseiten, der große Titel steht darunter am Anfang der Seite
      appBar: const GroupedNavBar(previousPageTitle: 'Zurück', showBorder: false),
      body: CustomScrollView(
        // federt auch auf Android wie auf dem iPhone, damit "Ziehen zum Aktualisieren" überall gleich geht
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          if (onRefresh != null && !loading) CupertinoSliverRefreshControl(onRefresh: onRefresh),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text(
                'Profil',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: AppColors.textStrong,
                ),
              ),
            ),
          ),
          ..._content(),
        ],
      ),
    );
  }

  List<Widget> _content() {
    if (loading) {
      return const [
        SliverFillRemaining(hasScrollBody: false, child: Center(child: CupertinoActivityIndicator(radius: 14))),
      ];
    }
    final data = userData;
    final deviceList = devices;
    if (error != null || data == null || deviceList == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _ErrorState(
            message: error ?? 'Dein Profil ist unvollständig.',
            onRetry: onRefresh,
            onLogout: onLogout,
          ),
        ),
      ];
    }

    return [
      SliverToBoxAdapter(child: _ProfileHeader(userData: data)),
      SliverToBoxAdapter(
        child: GroupedSection(
          children: [
            GroupedRow(icon: CupertinoIcons.person_fill, title: 'Persönliche Daten', onTap: onPersonalData ?? () {}),
            GroupedRow(
              icon: CupertinoIcons.dot_radiowaves_left_right,
              title: 'Messgeräte',
              value: '${deviceList.length}',
              onTap: onDevices ?? () {},
            ),
            GroupedRow(icon: FontAwesomeIcons.horseHead, title: 'Meine Pferde', onTap: onHorses),
          ],
        ),
      ),
      SliverToBoxAdapter(
        child: GroupedSection(
          children: [GroupedActionRow(title: 'Abmelden', destructive: true, onTap: onLogout)],
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 16)),
    ];
  }
}

/// Profilbild, Name und E-Mail in der Mitte, wie die Kontaktkarte auf dem iPhone
class _ProfileHeader extends StatelessWidget {
  final UserData userData;

  const _ProfileHeader({required this.userData});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
      child: Column(
        children: [
          ProfileAvatar(name: userData.name, imageUrl: userData.imageUrl),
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
            const SizedBox(height: 3),
            Text(
              userData.email,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, letterSpacing: -0.2, color: AppColors.textSoft),
            ),
          ],
        ],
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(CupertinoIcons.wifi_exclamationmark, size: 44, color: AppColors.textMuted),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, height: 1.35, color: AppColors.textSoft),
          ),
          const SizedBox(height: 18),
          if (onRetry != null) CupertinoButton.filled(onPressed: onRetry, child: const Text('Erneut laden')),
          CupertinoButton(
            onPressed: onLogout,
            child: const Text('Abmelden', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
