import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../db/secure_db.dart';
import '../providers/location_provider.dart';
import '../providers/mood_provider.dart';
import '../services/biometric_service.dart';
import '../services/firebase_messaging_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _zoneNameController = TextEditingController();
  final TextEditingController _radiusController = TextEditingController(text: '150');
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _contactTokenController = TextEditingController();

  final SecureDb _secureDb = SecureDb();
  final BiometricService _biometricService = BiometricService();
  late final FirebaseMessagingService _fcmService;

  bool _biometricEnabled = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _fcmService = FirebaseMessagingService(_secureDb);
    _loadSecureValues();
  }

  Future<void> _loadSecureValues() async {
    final contact = await _secureDb.loadTrustedContact();
    final contactToken = await _secureDb.loadTrustedContactToken();
    final bioEnabled = await _secureDb.isBiometricEnabled();
    final bioAvailable = kIsWeb ? false : await _biometricService.isAvailable();

    if (!mounted) {
      return;
    }

    setState(() {
      _contactController.text = contact ?? '';
      _contactTokenController.text = contactToken ?? '';
      _biometricEnabled = bioEnabled;
      _biometricAvailable = bioAvailable;
    });
  }

  @override
  void dispose() {
    _zoneNameController.dispose();
    _radiusController.dispose();
    _contactController.dispose();
    _contactTokenController.dispose();
    super.dispose();
  }

  Future<void> _saveTrustedContact() async {
    await _secureDb.saveTrustedContact(_contactController.text);
    await _secureDb.saveTrustedContactToken(_contactTokenController.text);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Acil kisi guvenli depolamaya kaydedildi.')),
    );
  }

  Future<void> _addCurrentLocationAsSafeZone() async {
    final position = await Geolocator.getCurrentPosition();
    final radius = double.tryParse(_radiusController.text) ?? 150;
    final name = _zoneNameController.text.trim().isEmpty
        ? 'Guvenli Alan ${DateTime.now().hour}:${DateTime.now().minute}'
        : _zoneNameController.text.trim();

    await ref.read(locationProvider.notifier).addSafeZone(
          name: name,
          latitude: position.latitude,
          longitude: position.longitude,
          radius: radius,
        );

    if (!mounted) {
      return;
    }

    _zoneNameController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Guvenli alan eklendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Guvenli Alanlar', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          TextField(
            controller: _zoneNameController,
            decoration: const InputDecoration(
              labelText: 'Guvenli alan adi',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _radiusController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Yaricap (metre)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _addCurrentLocationAsSafeZone,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Bulundugum Konumu Guvenli Alan Ekle'),
            ),
          ),
          const SizedBox(height: 12),
          ...location.safeZones.map(
            (zone) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(zone.name),
              subtitle: Text(
                '${zone.latitude.toStringAsFixed(5)}, ${zone.longitude.toStringAsFixed(5)} · ${zone.radiusMeters.toStringAsFixed(0)} m',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  ref.read(locationProvider.notifier).removeSafeZone(zone.id);
                },
              ),
            ),
          ),
          const Divider(height: 32),
          Text('Acil Kisi', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          TextField(
            controller: _contactController,
            decoration: const InputDecoration(
              labelText: 'Acil kisi adi/telefon',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _contactTokenController,
            decoration: const InputDecoration(
              labelText: 'Acil kisi FCM token',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final token = await _fcmService.initializeAndGetToken();
                if (!context.mounted) {
                  return;
                }
                if (token == null) {
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Bu cihazda FCM token alinamadi.')),
                  );
                  return;
                }

                await showDialog<void>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text('Bu Cihazin FCM Tokeni'),
                      content: SingleChildScrollView(child: Text(token)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('Kapat'),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: const Icon(Icons.key_outlined),
              label: const Text('Bu Cihazin FCM Tokenini Al'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _saveTrustedContact,
              child: const Text('Acil Kisiyi Kaydet'),
            ),
          ),
          const Divider(height: 32),
          Text('Guvenlik', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Biometrik giris (Face ID / Parmak izi)'),
            subtitle: Text(_biometricAvailable
                ? 'Cihaz biyometriyi destekliyor.'
                : 'Bu cihazda biyometri desteklenmiyor.'),
            value: _biometricEnabled,
            onChanged: !_biometricAvailable
                ? null
                : (value) async {
                    if (value) {
                      final ok = await _biometricService.authenticate();
                      if (!ok) {
                        return;
                      }
                    }

                    await _secureDb.setBiometricEnabled(value);
                    if (!mounted) {
                      return;
                    }
                    setState(() {
                      _biometricEnabled = value;
                    });
                  },
          ),
          const Divider(height: 32),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () async {
                await ref.read(moodProvider.notifier).flushQueue();
                if (!context.mounted) {
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Offline senkron kuyrugu denendi.')),
                );
              },
              icon: const Icon(Icons.sync),
              label: const Text('Offline Kuyrugu Senkronize Et'),
            ),
          ),
        ],
      ),
    );
  }
}
