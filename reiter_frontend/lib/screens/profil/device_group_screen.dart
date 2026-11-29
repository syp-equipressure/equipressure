import 'package:flutter/cupertino.dart';
import 'package:reiterappfrontend/models/group_member.dart';
import 'package:reiterappfrontend/services/device_service.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';
import 'package:reiterappfrontend/widgets/grouped_list.dart';
import 'package:reiterappfrontend/widgets/profile_avatar.dart';

/// Die Personen, die mit einem Gerät messen dürfen. Nach links wischen entfernt jemanden.
class DeviceGroupScreen extends StatefulWidget {
  final String deviceId;
  final String deviceName;

  const DeviceGroupScreen({super.key, required this.deviceId, required this.deviceName});

  @override
  State<DeviceGroupScreen> createState() => _DeviceGroupScreenState();
}

class _DeviceGroupScreenState extends State<DeviceGroupScreen> {
  List<GroupMember>? _members;
  bool _loadFailed = false;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final members = await DeviceService.getGroupMembers(widget.deviceId);
      if (mounted) setState(() => _members = members);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  /// Fragt nach und entfernt die Person. Gibt true zurück, wenn sie entfernt wurde.
  Future<bool> _removeMember(GroupMember member) async {
    final confirmed = await confirmDestructive(
      context,
      title: '${member.name} entfernen?',
      message: '${member.name} kann danach nicht mehr mit „${widget.deviceName}“ messen.',
      action: 'Entfernen',
    );
    if (!confirmed || !mounted) return false;

    setState(() => _isUpdating = true);
    try {
      await DeviceService.removeUserFromDevice(widget.deviceId, int.parse(member.id));
      if (!mounted) return false;
      setState(() => _members = _members?.where((m) => m.id != member.id).toList());
      return true;
    } catch (_) {
      if (mounted) {
        await showErrorAlert(
          context,
          title: 'Nicht entfernt',
          message: '${member.name} konnte nicht entfernt werden. Prüfe die Internetverbindung.',
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _addMember() async {
    final controller = TextEditingController();
    final userId = await showCupertinoDialog<int>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Mitglied hinzufügen'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            children: [
              const Text('Gib die Personen-ID der Person ein. Sie findet sie in ihrem Profil.'),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: controller,
                autofocus: true,
                placeholder: 'Personen-ID',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              final id = int.tryParse(controller.text.trim());
              if (id != null && id >= 0) Navigator.pop(context, id);
            },
            child: const Text('Hinzufügen'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (userId == null || !mounted) return;

    setState(() => _isUpdating = true);
    try {
      await DeviceService.addUserToDevice(widget.deviceId, userId);
      await _load();
    } catch (_) {
      if (!mounted) return;
      await showErrorAlert(
        context,
        title: 'Nicht hinzugefügt',
        message: 'Es gibt keine Person mit dieser ID, oder das Gerät hat keinen freien Platz mehr.',
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _transferOwnership() async {
    final candidates = (_members ?? []).where((member) => !member.isOwner).toList();
    if (candidates.isEmpty) {
      await showErrorAlert(
        context,
        title: 'Niemand zum Übergeben',
        message: 'Füge zuerst die Person zur Gerätegruppe hinzu, die das Gerät übernehmen soll.',
      );
      return;
    }

    final selected = await showCupertinoModalPopup<GroupMember>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Gerät übergeben an'),
        message: const Text('Die Person wird neue Besitzerin oder neuer Besitzer und kann das Gerät verwalten.'),
        actions: [
          for (final member in candidates)
            CupertinoActionSheetAction(onPressed: () => Navigator.pop(context, member), child: Text(member.name)),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
      ),
    );
    if (selected == null || !mounted) return;

    setState(() => _isUpdating = true);
    try {
      await DeviceService.changeDeviceOwner(widget.deviceId, int.parse(selected.id));
      await _load();
    } catch (_) {
      if (!mounted) return;
      await showErrorAlert(
        context,
        title: 'Nicht übergeben',
        message: 'Das Gerät konnte nicht an ${selected.name} übergeben werden. Versuche es später noch einmal.',
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DeviceGroupView(
      members: _members,
      loadFailed: _loadFailed,
      busy: _isUpdating,
      onRetry: _load,
      onAdd: _addMember,
      onRemove: _removeMember,
      onTransfer: _transferOwnership,
    );
  }
}

/// Aussehen der Gerätegruppe, ohne Logik
class DeviceGroupView extends StatelessWidget {
  final List<GroupMember>? members;
  final bool loadFailed;
  final bool busy;
  final VoidCallback onRetry;
  final VoidCallback onAdd;
  final Future<bool> Function(GroupMember member) onRemove;
  final VoidCallback onTransfer;

  const DeviceGroupView({
    super.key,
    required this.members,
    required this.loadFailed,
    required this.busy,
    required this.onRetry,
    required this.onAdd,
    required this.onRemove,
    required this.onTransfer,
  });

  @override
  Widget build(BuildContext context) {
    return GroupedPage(title: 'Gerätegruppe', previousPageTitle: 'Zurück', body: _body());
  }

  Widget _body() {
    if (loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, 80),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Die Gerätegruppe konnte nicht geladen werden.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppColors.textSoft),
              ),
              const SizedBox(height: 12),
              CupertinoButton.filled(onPressed: onRetry, child: const Text('Erneut laden')),
            ],
          ),
        ),
      );
    }
    final list = members;
    if (list == null) return const Center(child: CupertinoActivityIndicator(radius: 14));

    return ListView(
      padding: const EdgeInsets.only(top: 24),
      children: [
        GroupedSection(
          header: list.length == 1 ? '1 Mitglied' : '${list.length} Mitglieder',
          footer: 'Zum Entfernen eine Person nach links wischen.',
          dividerIndent: 70,
          children: [for (final member in list) _memberRow(member)],
        ),
        GroupedSection(
          footer: 'Übergib das Gerät, wenn es künftig jemand anderem gehören soll.',
          children: [
            GroupedActionRow(
              icon: CupertinoIcons.person_badge_plus,
              title: 'Mitglied hinzufügen',
              onTap: busy ? null : onAdd,
            ),
            GroupedActionRow(
              icon: CupertinoIcons.arrow_right_arrow_left,
              title: 'Gerät übergeben',
              onTap: busy ? null : onTransfer,
            ),
          ],
        ),
      ],
    );
  }

  Widget _memberRow(GroupMember member) {
    final row = GroupedRow(
      leading: ProfileAvatar(name: member.name, imageUrl: member.imageUrl ?? '', size: 40),
      title: member.name,
      value: member.isOwner ? 'Besitzer:in' : (member.isCurrentUser ? 'Du' : null),
    );
    // die Besitzerin oder der Besitzer und man selbst lassen sich nicht entfernen
    if (member.isOwner || member.isCurrentUser) return row;
    return Dismissible(
      key: ValueKey(member.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onRemove(member),
      background: Container(
        color: AppColors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Text('Entfernen', style: TextStyle(color: AppColors.onPrimary, fontSize: 17)),
      ),
      child: ColoredBox(color: AppColors.surface, child: row),
    );
  }
}
