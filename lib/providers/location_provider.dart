import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/safe_zone.dart';
import '../services/geofence_service.dart';

class LocationState {
  const LocationState({
    this.safeZones = const <SafeZone>[],
    this.outsideSafeZone = false,
    this.loading = false,
    this.error,
  });

  final List<SafeZone> safeZones;
  final bool outsideSafeZone;
  final bool loading;
  final String? error;

  LocationState copyWith({
    List<SafeZone>? safeZones,
    bool? outsideSafeZone,
    bool? loading,
    String? error,
  }) {
    return LocationState(
      safeZones: safeZones ?? this.safeZones,
      outsideSafeZone: outsideSafeZone ?? this.outsideSafeZone,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier(this._service) : super(const LocationState()) {
    load();
  }

  final GeofenceService _service;

  Future<void> load() async {
    state = state.copyWith(loading: true, error: null);
    final zones = await _service.loadSafeZones();
    state = state.copyWith(safeZones: zones, loading: false, error: null);
    await refreshOutsideState();
  }

  Future<void> refreshOutsideState() async {
    final position = await _service.getCurrentPosition();
    if (position == null) {
      return;
    }

    final outside = _service.isOutsideSafeZones(position, state.safeZones);
    state = state.copyWith(outsideSafeZone: outside, error: null);
  }

  Future<void> addSafeZone({
    required String name,
    required double latitude,
    required double longitude,
    required double radius,
  }) async {
    final zone = SafeZone(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radius,
    );

    final updated = <SafeZone>[...state.safeZones, zone];
    await _service.saveSafeZones(updated);
    state = state.copyWith(safeZones: updated, error: null);
    await refreshOutsideState();
  }

  Future<void> removeSafeZone(String id) async {
    final updated = state.safeZones.where((z) => z.id != id).toList();
    await _service.saveSafeZones(updated);
    state = state.copyWith(safeZones: updated, error: null);
    await refreshOutsideState();
  }
}

final geofenceServiceProvider = Provider<GeofenceService>((ref) {
  return GeofenceService();
});

final locationProvider =
    StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  final service = ref.watch(geofenceServiceProvider);
  return LocationNotifier(service);
});
