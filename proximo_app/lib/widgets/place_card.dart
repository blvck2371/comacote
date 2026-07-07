import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/place.dart';
import '../theme/app_theme.dart';
import 'bouncy.dart';

/// Carte d'un commerce dans la liste : entrée animée en cascade,
/// badge de distance fiable et temps de marche estimé.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.index,
    required this.onTap,
  });

  final Place place;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Bouncy(
      scaleFactor: 0.97,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          children: [
            Hero(
              tag: 'place-icon-${place.id}',
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: place.category.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    place.category.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    place.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _Pill(
                        icon: Icons.near_me_rounded,
                        label: place.distanceLabel,
                        color: place.category.color,
                        filled: true,
                      ),
                      const SizedBox(width: 8),
                      _Pill(
                        icon: Icons.directions_walk_rounded,
                        label: place.walkTimeLabel,
                        color: AppTheme.inkSoft,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppTheme.inkSoft, size: 26),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: (45 * index).clamp(0, 450)))
        .fadeIn(duration: 320.ms)
        .slideY(begin: 0.25, curve: Curves.easeOutCubic)
        .scaleXY(begin: 0.96, curve: Curves.easeOutBack);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.color,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: filled
            ? color.withValues(alpha: 0.14)
            : AppTheme.background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: filled ? color : AppTheme.inkSoft),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: filled ? color : AppTheme.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
