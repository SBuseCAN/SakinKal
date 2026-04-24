import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/location_provider.dart';
import '../providers/mood_provider.dart';
import '../providers/panic_provider.dart';
import '../services/geofence_service.dart';
import '../services/shake_detector.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  ShakeDetector? _detector;

  @override
  void initState() {
    super.initState();
    _setupDetector();
    _refreshGeofenceState();
  }

  void _setupDetector() {
    _detector = ShakeDetector(
      thresholdProvider: () => ref.read(panicProvider).threshold,
      onMagnitude: (magnitude) {
        ref.read(panicProvider.notifier).setMagnitude(magnitude);
      },
      onShake: (magnitude) async {
        final panicState = ref.read(panicProvider);
        if (!panicState.shakeEnabled || !mounted) {
          return;
        }

        final geo = GeofenceService();
        final position = await geo.getCurrentPosition();
        await ref.read(panicProvider.notifier).addEvent(
              trigger: 'shake',
              peakMagnitude: magnitude,
              latitude: position?.latitude,
              longitude: position?.longitude,
            );
        if (!mounted) {
          return;
        }
        context.push('/panic');
      },
    );

    _detector?.start();
  }

  Future<void> _refreshGeofenceState() async {
    await ref.read(locationProvider.notifier).refreshOutsideState();
    final outside = ref.read(locationProvider).outsideSafeZone;
    ref.read(panicProvider.notifier).setOutsideSafeZone(outside);
  }

  @override
  void dispose() {
    _detector?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(panicProvider);
    final location = ref.watch(locationProvider);
    final mood = ref.watch(moodProvider);
    final notifier = ref.read(panicProvider.notifier);
    final cs = Theme.of(context).colorScheme;

    ref.listen<LocationState>(locationProvider, (previous, next) {
      if (previous?.outsideSafeZone != next.outsideSafeZone) {
        ref.read(panicProvider.notifier).setOutsideSafeZone(next.outsideSafeZone);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sakin Kal'),
        actions: [
          IconButton(
            tooltip: 'Ayarlar',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            tooltip: 'Kriz gecmisi',
            onPressed: () => context.push('/history'),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: 'Uygulama aciklamasi',
                child: Text(
                  'Panik aninda ekrana bakmadan nefes ritmini takip et.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: cs.primaryContainer,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Anlik titreme siddeti: ${state.currentMagnitude.toStringAsFixed(2)} m/s²'),
                    const SizedBox(height: 8),
                    Text('Esik degeri: ${state.threshold.toStringAsFixed(0)} m/s²'),
                    const SizedBox(height: 8),
                    Text(location.outsideSafeZone
                        ? 'Mod: Guvenli alan disi (daha hassas)'
                        : 'Mod: Guvenli alan ici'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                label: 'Panik modunu manuel baslat',
                button: true,
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: () {
                      notifier.addEvent(
                        trigger: 'manual',
                        peakMagnitude: state.currentMagnitude,
                      );
                      context.push('/panic');
                    },
                    child: const Text('Panik Modunu Baslat'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Shake algilama aktif'),
                value: state.shakeEnabled,
                onChanged: (value) {
                  notifier.setShakeEnabled(value);
                },
              ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _refreshGeofenceState,
                  icon: const Icon(Icons.gps_fixed),
                  label: const Text('Guvenli alan durumunu yenile'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(moodProvider.notifier).createCheckin();
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Yeni mood check-in olusturuldu.')),
                    );
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Mood Check-in Tetikle'),
                ),
              ),
              const SizedBox(height: 8),
              Text('Toplam check-in kaydi: ${mood.entries.length}'),
              const Spacer(),
              Text(
                'Konum tabanli hassasiyet aktif. Guvenli alan disinda shake esigi otomatik dusurulur.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}