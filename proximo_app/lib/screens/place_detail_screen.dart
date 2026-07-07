import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/bouncy.dart';

/// Fiche détaillée d'un commerce : mini-carte, infos OSM réelles
/// (horaires, téléphone, site web) et lancement d'itinéraire.
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.place});

  final Place place;

  Future<void> _openDirections() async {
    final lat = place.position.latitude;
    final lon = place.position.longitude;
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&travelmode=walking',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _call() async {
    final phone = place.phone;
    if (phone == null) return;
    await launchUrl(Uri.parse('tel:${phone.replaceAll(' ', '')}'));
  }

  Future<void> _openWebsite() async {
    final site = place.website;
    if (site == null) return;
    await launchUrl(Uri.parse(site), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = place.category.color;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: color,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Bouncy(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: AppTheme.ink),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: FlutterMap(
                options: MapOptions(
                  initialCenter: place.position,
                  initialZoom: 16.5,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.proximo.proximo',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: place.position,
                        width: 52,
                        height: 52,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: color, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              place.category.emoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scaleXY(
                              begin: 1,
                              end: 1.12,
                              duration: 900.ms,
                              curve: Curves.easeInOut,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: 'place-icon-${place.id}',
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              place.category.emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(place.name,
                                style: theme.textTheme.headlineMedium
                                    ?.copyWith(fontSize: 24)),
                            const SizedBox(height: 4),
                            Text(
                              place.subtitle,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.2),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _StatCard(
                        icon: Icons.near_me_rounded,
                        value: place.distanceLabel,
                        label: 'à vol d\'oiseau',
                        color: color,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        icon: Icons.directions_walk_rounded,
                        value: place.walkTimeLabel,
                        label: 'à pied env.',
                        color: AppTheme.primary,
                      ),
                    ],
                  )
                      .animate(delay: 100.ms)
                      .fadeIn(duration: 350.ms)
                      .slideY(begin: 0.25, curve: Curves.easeOutBack),
                  const SizedBox(height: 22),
                  if (place.address.isNotEmpty)
                    _InfoTile(
                      icon: Icons.place_rounded,
                      title: 'Adresse',
                      value: place.address,
                    ),
                  if (place.openingHours != null)
                    _InfoTile(
                      icon: Icons.schedule_rounded,
                      title: 'Horaires',
                      value: place.openingHours!,
                    ),
                  if (place.phone != null)
                    _InfoTile(
                      icon: Icons.phone_rounded,
                      title: 'Téléphone',
                      value: place.phone!,
                      onTap: _call,
                    ),
                  if (place.website != null)
                    _InfoTile(
                      icon: Icons.language_rounded,
                      title: 'Site web',
                      value: place.website!,
                      onTap: _openWebsite,
                    ),
                  const SizedBox(height: 26),
                  Bouncy(
                    onTap: _openDirections,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, Color.lerp(color, Colors.black, 0.25)!],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.navigation_rounded, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            'Itinéraire',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate(delay: 250.ms)
                      .fadeIn(duration: 400.ms)
                      .scaleXY(begin: 0.9, curve: Curves.elasticOut, duration: 700.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: color),
            ),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12)),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.open_in_new_rounded,
                size: 18, color: AppTheme.inkSoft),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.1);

    if (onTap == null) return tile;
    return Bouncy(scaleFactor: 0.98, onTap: onTap, child: tile);
  }
}
