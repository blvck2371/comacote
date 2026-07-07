import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../models/place_category.dart';
import '../services/location_service.dart';
import '../services/overpass_service.dart';
import '../theme/app_theme.dart';
import '../widgets/bouncy.dart';
import '../widgets/category_selector.dart';
import '../widgets/place_card.dart';
import '../widgets/places_map.dart';
import '../widgets/radar_pulse.dart';
import '../widgets/shimmer_list.dart';
import 'place_detail_screen.dart';

enum _ViewMode { list, map }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _locationService = LocationService();
  final _overpassService = OverpassService();

  LatLng? _position;
  bool _usingFallback = false;

  PlaceCategory _category = PlaceCategory.tout;
  int _radius = 1000;
  _ViewMode _viewMode = _ViewMode.list;

  bool _locating = true;
  bool _searching = false;
  String? _error;
  List<Place> _places = [];

  static const _radiusOptions = [500, 1000, 2000, 5000];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      final position = await _locationService.getCurrentPosition();
      _position = position;
      _usingFallback = false;
    } on LocationException catch (e) {
      _position = LocationService.fallback;
      _usingFallback = true;
      _error = e.message;
    } catch (_) {
      _position = LocationService.fallback;
      _usingFallback = true;
    }
    setState(() => _locating = false);
    await _search();
  }

  Future<void> _search() async {
    final position = _position;
    if (position == null) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final places = await _overpassService.searchNearby(
        center: position,
        category: _category,
        radiusMeters: _radius,
      );
      if (!mounted) return;
      setState(() => _places = places);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _onCategorySelected(PlaceCategory category) {
    if (category == _category) return;
    setState(() => _category = category);
    _search();
  }

  void _onRadiusSelected(int radius) {
    if (radius == _radius) return;
    setState(() => _radius = radius);
    _search();
  }

  void _openPlace(Place place) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: PlaceDetailScreen(place: place),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 14),
            CategorySelector(
              selected: _category,
              onSelected: _onCategorySelected,
            ),
            const SizedBox(height: 12),
            _buildRadiusRow(),
            const SizedBox(height: 12),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: _buildViewToggle(),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Autour de toi 📍',
                  style: theme.textTheme.headlineMedium,
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.3),
                const SizedBox(height: 4),
                Text(
                  _locating
                      ? 'Localisation en cours…'
                      : _usingFallback
                          ? 'Position approximative (GPS refusé)'
                          : 'Position GPS en temps réel',
                  style: theme.textTheme.bodyMedium,
                ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
              ],
            ),
          ),
          Bouncy(
            onTap: _bootstrap,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppTheme.softShadow,
              ),
              child: Icon(
                _locating
                    ? Icons.my_location_rounded
                    : Icons.refresh_rounded,
                color: AppTheme.primary,
              ),
            ),
          ).animate(delay: 150.ms).fadeIn().scaleXY(
                begin: 0.6,
                curve: Curves.elasticOut,
                duration: 600.ms,
              ),
        ],
      ),
    );
  }

  Widget _buildRadiusRow() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _radiusOptions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final radius = _radiusOptions[index];
          final isSelected = radius == _radius;
          final label = radius < 1000 ? '$radius m' : '${radius ~/ 1000} km';
          return Bouncy(
            onTap: () => _onRadiusSelected(radius),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.ink : AppTheme.surface,
                borderRadius: BorderRadius.circular(30),
                boxShadow: AppTheme.softShadow,
              ),
              child: Text(
                'Rayon $label',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppTheme.inkSoft,
                ),
              ),
            ),
          );
        },
      ),
    ).animate(delay: 200.ms).fadeIn(duration: 350.ms).slideX(begin: 0.1);
  }

  Widget _buildViewToggle() {
    final isList = _viewMode == _ViewMode.list;
    return Bouncy(
      onTap: () => setState(() {
        _viewMode = isList ? _ViewMode.map : _ViewMode.list;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primary, AppTheme.primaryDark],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.45),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => RotationTransition(
                turns: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Icon(
                isList ? Icons.map_rounded : Icons.view_list_rounded,
                key: ValueKey(isList),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isList ? 'Carte' : 'Liste',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 400.ms).fadeIn().slideY(
          begin: 1,
          curve: Curves.easeOutBack,
          duration: 500.ms,
        );
  }

  Widget _buildBody() {
    if (_locating) {
      return _buildSearchingState('Recherche de ta position…');
    }
    if (_searching && _places.isEmpty) {
      return const ShimmerList();
    }
    if (_error != null && _places.isEmpty) {
      return _buildErrorState();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      child: _viewMode == _ViewMode.map
          ? PlacesMap(
              key: const ValueKey('map'),
              center: _position!,
              places: _places,
              onPlaceTap: _openPlace,
            )
          : _buildList(),
    );
  }

  Widget _buildList() {
    if (_places.isEmpty) {
      return _buildEmptyState();
    }
    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _search,
      child: ListView.builder(
        key: ValueKey('list-${_category.name}-$_radius'),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
        itemCount: _places.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '${_places.length} résultat${_places.length > 1 ? 's' : ''} trouvé${_places.length > 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.bodyMedium,
              ).animate().fadeIn(),
            );
          }
          final place = _places[index - 1];
          return PlaceCard(
            place: place,
            index: index - 1,
            onTap: () => _openPlace(place),
          );
        },
      ),
    );
  }

  Widget _buildSearchingState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const RadarPulse(),
          const SizedBox(height: 20),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_category.emoji, style: const TextStyle(fontSize: 56))
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -10, duration: 900.ms, curve: Curves.easeInOut),
          const SizedBox(height: 16),
          Text(
            'Aucun résultat dans ce rayon',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Essaie d\'élargir le rayon de recherche 🔎',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ).animate().fadeIn(duration: 350.ms).scaleXY(begin: 0.9),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😕', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 14),
            Text(
              'Oups, un souci…',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            Bouncy(
              onTap: _search,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'Réessayer',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ).animate().fadeIn(duration: 300.ms).scaleXY(begin: 0.92),
      ),
    );
  }
}
