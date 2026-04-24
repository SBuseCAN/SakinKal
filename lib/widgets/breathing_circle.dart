import 'package:flutter/material.dart';

class BreathingCircle extends StatelessWidget {
  const BreathingCircle({
    super.key,
    required this.phase,
  });

  final String phase;

  @override
  Widget build(BuildContext context) {
    final isInhale = phase == 'Nefes al';
    final isHold = phase == 'Tut';
    final size = isInhale
        ? 220.0
        : isHold
            ? 180.0
            : 120.0;

    final color = isInhale
        ? const Color(0xFF78C7FF)
        : isHold
            ? const Color(0xFFF6C86A)
            : const Color(0xFFFF8E8E);

    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
