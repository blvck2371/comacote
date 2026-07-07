import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Animation "radar" : cercles concentriques qui se propagent en boucle
/// autour d'un point central, utilisée pendant la recherche de commerces.
class RadarPulse extends StatefulWidget {
  const RadarPulse({super.key, this.size = 160, this.color = AppTheme.primary});

  final double size;
  final Color color;

  @override
  State<RadarPulse> createState() => _RadarPulseState();
}

class _RadarPulseState extends State<RadarPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _RadarPainter(progress: _controller.value, color: widget.color),
          child: Center(
            child: Container(
              width: widget.size * 0.22,
              height: widget.size * 0.22,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.5),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: const Icon(Icons.near_me_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.width / 2;

    // Trois ondes déphasées pour un effet de propagation continue.
    for (var i = 0; i < 3; i++) {
      final wave = (progress + i / 3) % 1;
      final radius = maxRadius * wave;
      final opacity = (1 - wave).clamp(0.0, 1.0) * 0.35;
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_RadarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
