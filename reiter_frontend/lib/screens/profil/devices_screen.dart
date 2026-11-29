import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:reiterappfrontend/models/device.dart';
import 'package:reiterappfrontend/services/device_connection_service.dart';
import 'package:reiterappfrontend/services/device_service.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';
import 'package:reiterappfrontend/widgets/grouped_list.dart';
import 'device_group_screen.dart';

/// Die Satteldruckmessgeräte der Person. "+" fügt per QR-Code ein Gerät hinzu,
/// ein Gerät antippen öffnet seine Details.
class DevicesScreen extends StatefulWidget {
  final List<Device> devices;
  final String ownerId;

  const DevicesScreen({super.key, required this.devices, required this.ownerId});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  Future<void> _scanQRCode() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => _QRCodeScannerScreen(onCodeScanned: (code) => Navigator.pop(context, code)),
      ),
    );
    if (code != null && mounted) await _handleScannedCode(code);
  }

  Future<void> _handleScannedCode(String code) async {
    final List<DeviceCategory> categories;
    try {
      categories = await DeviceService.getCategories();
    } catch (_) {
      if (!mounted) return;
      await showErrorAlert(
        context,
        title: 'Gerät nicht hinzugefügt',
        message:
            'Die Gerätearten konnten nicht geladen werden. Prüfe die Internetverbindung und scanne den Code noch einmal.',
      );
      return;
    }
    if (!mounted) return;

    // die Geräteart aus einer Liste von unten wählen
    final categoryId = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                'Welches Gerät hast du?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textStrong),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Gerätenummer $code', style: const TextStyle(fontSize: 13, color: AppColors.textSoft)),
            ),
            for (final category in categories)
              ListTile(
                leading: const Icon(Icons.sensors),
                title: Text(category.name),
                subtitle: Text(
                  category.numOfAllowedPeople == 0
                      ? 'Nur für dich'
                      : 'Bis zu ${category.numOfAllowedPeople} weitere Personen',
                ),
                onTap: () => Navigator.pop(context, category.id),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (categoryId == null || !mounted) return;

    try {
      final device = await DeviceService.addDevice(
        deviceId: code,
        ownerId: int.parse(widget.ownerId),
        categoryId: categoryId,
      );
      if (!mounted) return;
      if (device != null) setState(() => widget.devices.add(device));
    } catch (error) {
      if (!mounted) return;
      await showErrorAlert(
        context,
        title: 'Gerät nicht hinzugefügt',
        message: 'Das Gerät konnte nicht hinzugefügt werden. Vielleicht gehört es schon jemand anderem.',
      );
    }
  }

  Future<void> _openDevice(Device device) async {
    final removed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => _DeviceDetailScreen(device: device)),
    );
    if (removed == true && mounted) {
      setState(() => widget.devices.removeWhere((d) => d.id == device.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DevicesView(devices: widget.devices, onAdd: _scanQRCode, onOpen: _openDevice);
  }
}

/// Aussehen der Geräteliste, ohne Logik
class DevicesView extends StatelessWidget {
  final List<Device> devices;
  final VoidCallback onAdd;
  final ValueChanged<Device> onOpen;

  const DevicesView({super.key, required this.devices, required this.onAdd, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return GroupedPage(
      title: 'Messgeräte',
      // wie auf der Pferde-Seite: runder Knopf unten rechts
      floatingActionButton: devices.isEmpty
          ? null
          : FloatingActionButton(tooltip: 'Gerät hinzufügen', onPressed: onAdd, child: const Icon(Icons.add)),
      body: devices.isEmpty
          ? _EmptyDevices(onAdd: onAdd)
          : ListView(
              padding: const EdgeInsets.only(top: 16),
              children: [
                GroupedSection(
                  footer: 'Mit „+“ fügst du ein weiteres Gerät hinzu, indem du den QR-Code auf dem Gerät scannst.',
                  children: [
                    for (final device in devices)
                      GroupedRow(
                        icon: Icons.sensors,
                        title: device.name,
                        subtitle: device.number,
                        onTap: () => onOpen(device),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Noch kein Gerät: erklärt, wie man eines hinzufügt
class _EmptyDevices extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyDevices({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_scanner, size: 52, color: AppColors.textMuted),
            const SizedBox(height: 14),
            const Text(
              'Noch kein Messgerät',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.textStrong,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Scanne den QR-Code auf deiner Sensor-Satteldecke, um sie mit der App zu verbinden.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.35, color: AppColors.textSoft),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('QR-Code scannen'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Details eines Geräts: Nummer, Verbindung, Gerätegruppe und Entfernen.
/// Gibt true zurück, wenn das Gerät entfernt wurde.
class _DeviceDetailScreen extends StatefulWidget {
  final Device device;

  const _DeviceDetailScreen({required this.device});

  @override
  State<_DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<_DeviceDetailScreen> {
  bool _removing = false;

  Future<void> _remove() async {
    final device = widget.device;
    final confirmed = await confirmDestructive(
      context,
      title: 'Gerät entfernen?',
      message:
          '„${device.name}“ (${device.number}) wird aus deinem Konto entfernt. '
          'Alle Personen der Gerätegruppe verlieren den Zugriff.',
      action: 'Entfernen',
    );
    if (!confirmed || !mounted) return;

    setState(() => _removing = true);
    try {
      await DeviceService.deleteDevice(device.id);
      if (mounted) Navigator.pop(context, true);
    } on DeviceApiException catch (error) {
      if (!mounted) return;
      setState(() => _removing = false);
      await showErrorAlert(
        context,
        title: 'Gerät nicht entfernt',
        message: error.isConflict
            ? 'Mit dem Gerät wurde schon gemessen. Lösche zuerst die Messungen.'
            : error.statusCode == 403
            ? 'Nur die Besitzerin oder der Besitzer kann das Gerät entfernen.'
            : 'Das Gerät konnte nicht entfernt werden. Versuche es später noch einmal.',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _removing = false);
      await showErrorAlert(
        context,
        title: 'Gerät nicht entfernt',
        message: 'Das Gerät konnte nicht entfernt werden. Prüfe die Internetverbindung.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    final connection = DeviceConnectionService();
    return GroupedPage(
      title: device.name,
      body: ListenableBuilder(
        listenable: connection,
        builder: (context, _) {
          final connected = connection.isConnectedTo(device);
          final connecting = connection.isConnectingTo(device);
          final error = connection.errorFor(device);
          return ListView(
            padding: const EdgeInsets.only(top: 16),
            children: [
              GroupedSection(
                dividerIndent: 16,
                children: [
                  GroupedValueRow(label: 'Geräteart', value: device.name),
                  GroupedValueRow(label: 'Gerätenummer', value: device.number),
                ],
              ),
              GroupedSection(
                header: 'Verbindung',
                footer: error ?? 'Das Gerät verbindet sich per Bluetooth mit diesem Handy.',
                dividerIndent: 16,
                children: [
                  _ConnectionStatusRow(connected: connected, connecting: connecting, simulated: connection.isSimulated),
                  GroupedActionRow(
                    title: connected ? 'Trennen' : (connecting ? 'Verbinde …' : 'Verbinden'),
                    onTap: connecting ? null : (connected ? connection.disconnect : () => connection.connect(device)),
                  ),
                ],
              ),
              GroupedSection(
                footer: 'Personen in der Gerätegruppe dürfen mit diesem Gerät messen.',
                children: [
                  GroupedRow(
                    icon: Icons.group_outlined,
                    title: 'Gerätegruppe',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DeviceGroupScreen(deviceId: device.id, deviceName: device.name),
                      ),
                    ),
                  ),
                ],
              ),
              GroupedSection(
                children: [
                  GroupedActionRow(title: 'Gerät entfernen', destructive: true, onTap: _removing ? null : _remove),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Status der Bluetooth-Verbindung mit farbigem Punkt
class _ConnectionStatusRow extends StatelessWidget {
  final bool connected;
  final bool connecting;
  final bool simulated;

  const _ConnectionStatusRow({required this.connected, required this.connecting, required this.simulated});

  @override
  Widget build(BuildContext context) {
    final color = connected ? AppColors.success : (connecting ? AppColors.warning : AppColors.textMuted);
    final label = connected
        ? (simulated ? 'Verbunden (Simulation)' : 'Verbunden')
        : (connecting ? 'Verbinde …' : 'Nicht verbunden');
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Text('Status', style: groupedLabelStyle),
            const Spacer(),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(label, style: groupedDataStyle),
          ],
        ),
      ),
    );
  }
}

class _QRCodeScannerScreen extends StatefulWidget {
  final Function(String) onCodeScanned;

  const _QRCodeScannerScreen({required this.onCodeScanned});

  @override
  State<_QRCodeScannerScreen> createState() => _QRCodeScannerScreenState();
}

class _QRCodeScannerScreenState extends State<_QRCodeScannerScreen> {
  late MobileScannerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.surface),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('QR-Code scannen', style: TextStyle(color: AppColors.surface)),
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final barcode = barcodes.first;
            final code = barcode.rawValue ?? '';
            if (code.isNotEmpty) {
              widget.onCodeScanned(code);
            }
          }
        },
        errorBuilder: (context, error) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt, color: AppColors.surface, size: 48),
                const SizedBox(height: 16),
                const Text('Kamera wird benötigt', style: TextStyle(color: AppColors.surface, fontSize: 16)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Zurück'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
