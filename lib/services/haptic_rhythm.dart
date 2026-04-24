import 'dart:async';

import 'package:flutter/services.dart';

class HapticRhythmService {
  Timer? _timer;
  String _phase = 'Nefes al';
  int _secondsLeft = 4;

  String get phase => _phase;
  int get secondsLeft => _secondsLeft;

  void start({required void Function(String phase, int secondsLeft) onTick}) {
    stop();
    _phase = 'Nefes al';
    _secondsLeft = 4;
    onTick(_phase, _secondsLeft);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      await HapticFeedback.heavyImpact();
      _secondsLeft -= 1;

      if (_secondsLeft <= 0) {
        if (_phase == 'Nefes al') {
          _phase = 'Tut';
          _secondsLeft = 7;
        } else if (_phase == 'Tut') {
          _phase = 'Ver';
          _secondsLeft = 8;
        } else {
          _phase = 'Nefes al';
          _secondsLeft = 4;
        }
      }

      onTick(_phase, _secondsLeft);
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
