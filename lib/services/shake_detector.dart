import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

class ShakeDetector {
  ShakeDetector({
    required this.thresholdProvider,
    required this.onMagnitude,
    required this.onShake,
  });

  final double Function() thresholdProvider;
  final void Function(double magnitude) onMagnitude;
  final void Function(double magnitude) onShake;

  StreamSubscription<AccelerometerEvent>? _subscription;
  DateTime _lastTrigger = DateTime.fromMillisecondsSinceEpoch(0);

  void start() {
    _subscription = accelerometerEventStream().listen((event) {
      final magnitude =
          sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      onMagnitude(magnitude);

      final now = DateTime.now();
      final inCooldown = now.difference(_lastTrigger).inSeconds < 4;
      if (inCooldown) {
        return;
      }

      if (magnitude > thresholdProvider()) {
        _lastTrigger = now;
        onShake(magnitude);
      }
    });
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
