import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Enveloppe n'importe quel widget avec un effet "bounce" tactile :
/// compression élastique à l'appui puis rebond au relâchement,
/// accompagné d'un léger retour haptique.
class Bouncy extends StatefulWidget {
  const Bouncy({
    super.key,
    required this.child,
    this.onTap,
    this.scaleFactor = 0.94,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleFactor;

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: const Duration(milliseconds: 320),
  );

  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: widget.scaleFactor,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
    reverseCurve: Curves.elasticOut,
  ));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _release({required bool triggerTap}) {
    _controller.reverse();
    if (triggerTap) {
      HapticFeedback.lightImpact();
      widget.onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _release(triggerTap: true),
      onTapCancel: () => _release(triggerTap: false),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
