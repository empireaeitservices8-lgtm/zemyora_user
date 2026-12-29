import 'package:flutter/material.dart';

class ZemyoraBackground extends StatelessWidget {
  final Widget child;

  const ZemyoraBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFF5F2EB),
      ),
      child: Stack(
        children: [
          // Upper-left soft sage wash (#B8D3A6 -> #C8D9B7 -> #E2EAD3 -> transparent)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.95, -0.92),
                  radius: 1.35,
                  colors: [
                    const Color(0xFFB8D3A6),
                    const Color(0xFFC8D9B7).withValues(alpha: 0.88),
                    const Color(0xFFE2EAD3).withValues(alpha: 0.55),
                    const Color(0xFFF5F2EB).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.30, 0.62, 1.0],
                ),
              ),
            ),
          ),
          // Lower-right warm pistachio-sage wash (#E0E8BF -> #E4EBC9 -> transparent)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, 0.76),
                  radius: 1.25,
                  colors: [
                    const Color(0xFFE0E8BF),
                    const Color(0xFFE4EBC9).withValues(alpha: 0.78),
                    const Color(0xFFEAEED7).withValues(alpha: 0.40),
                    const Color(0xFFF6F3EC).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.35, 0.68, 1.0],
                ),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: child,
          ),
        ],
      ),
    );
  }
}
