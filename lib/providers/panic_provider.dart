import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/panic_event.dart';
import '../services/local_history_service.dart';

class PanicState {
  const PanicState({
    this.outsideSafeZone = false,
    this.shakeEnabled = true,
    this.currentMagnitude = 0,
    this.history = const <PanicEvent>[],
  });

  final bool outsideSafeZone;
  final bool shakeEnabled;
  final double currentMagnitude;
  final List<PanicEvent> history;

  double get threshold => outsideSafeZone ? 12 : 15;

  PanicState copyWith({
    bool? outsideSafeZone,
    bool? shakeEnabled,
    double? currentMagnitude,
    List<PanicEvent>? history,
  }) {
    return PanicState(
      outsideSafeZone: outsideSafeZone ?? this.outsideSafeZone,
      shakeEnabled: shakeEnabled ?? this.shakeEnabled,
      currentMagnitude: currentMagnitude ?? this.currentMagnitude,
      history: history ?? this.history,
    );
  }
}

class PanicNotifier extends StateNotifier<PanicState> {
  PanicNotifier(this._historyService) : super(const PanicState()) {
    _loadHistory();
  }

  final LocalHistoryService _historyService;

  Future<void> _loadHistory() async {
    final history = await _historyService.loadPanicHistory();
    state = state.copyWith(history: history);
  }

  void setMagnitude(double value) {
    state = state.copyWith(currentMagnitude: value);
  }

  void setShakeEnabled(bool value) {
    state = state.copyWith(shakeEnabled: value);
  }

  void setOutsideSafeZone(bool value) {
    state = state.copyWith(outsideSafeZone: value);
  }

  Future<void> addEvent({
    required String trigger,
    required double peakMagnitude,
    double? latitude,
    double? longitude,
  }) async {
    final event = PanicEvent(
      timestampIso: DateTime.now().toIso8601String(),
      trigger: trigger,
      peakMagnitude: peakMagnitude,
      outsideSafeZone: state.outsideSafeZone,
      latitude: latitude,
      longitude: longitude,
    );

    final updated = <PanicEvent>[event, ...state.history].take(30).toList();
    state = state.copyWith(history: updated);
    await _historyService.savePanicHistory(updated);
  }
}

final localHistoryServiceProvider = Provider<LocalHistoryService>((ref) {
  return LocalHistoryService();
});

final panicProvider = StateNotifierProvider<PanicNotifier, PanicState>((ref) {
  final service = ref.watch(localHistoryServiceProvider);
  return PanicNotifier(service);
});