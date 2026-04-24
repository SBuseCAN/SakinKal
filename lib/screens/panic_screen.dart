import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/haptic_rhythm.dart';
import '../widgets/breathing_circle.dart';

class PanicScreen extends StatefulWidget {
  const PanicScreen({super.key});

  @override
  State<PanicScreen> createState() => _PanicScreenState();
}

class _PanicScreenState extends State<PanicScreen> {
  final HapticRhythmService _rhythmService = HapticRhythmService();

  String _phase = 'Nefes al';
  int _secondsLeft = 4;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _startRhythm();
  }

  @override
  void dispose() {
    _rhythmService.stop();
    super.dispose();
  }

  void _startRhythm() {
    setState(() {
      _running = true;
      _phase = 'Nefes al';
      _secondsLeft = 4;
    });

    _rhythmService.start(onTick: (phase, secondsLeft) {
      if (!mounted) {
        return;
      }

      setState(() {
        _phase = phase;
        _secondsLeft = secondsLeft;
      });
    });
  }

  void _stopRhythm() {
    _rhythmService.stop();
    setState(() {
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isInhale = _phase == 'Nefes al';
    final isHold = _phase == 'Tut';

    final background = isInhale
        ? const Color(0xFFD9F3FF)
        : isHold
            ? const Color(0xFFFFF4D6)
            : const Color(0xFFFFDDDD);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Semantics(
                  label: 'Ana ekrana don',
                  button: true,
                  child: IconButton.filledTonal(
                    icon: const Icon(Icons.close),
                    onPressed: () => context.pop(),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _phase,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              BreathingCircle(phase: _phase),
              const SizedBox(height: 16),
              Text(
                '$_secondsLeft',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Telefonu avucunda tut. Titresim ritmi seni yonlendirecek.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _running ? _stopRhythm : _startRhythm,
                  child: Text(_running ? 'Ritmi Durdur' : 'Ritmi Baslat'),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}