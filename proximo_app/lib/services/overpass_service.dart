import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../models/place_category.dart';

/// Interroge l'API Overpass (données OpenStreetMap en temps réel) pour
/// trouver les commerces autour d'une position, avec bascule automatique
/// entre plusieurs miroirs en cas d'indisponibilité.
class OverpassService {
  OverpassService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const List<String> _mirrors = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
    'https://overpass.private.coffee/api/interpreter',
  ];

  /// Recherche les lieux d'une catégorie dans un rayon donné (en mètres).
  Future<List<Place>> searchNearby({
    required LatLng center,
    required PlaceCategory category,
    int radiusMeters = 1500,
  }) async {
    final query = _buildQuery(center, category, radiusMeters);

    Object? lastError;
    for (final mirror in _mirrors) {
      try {
        final response = await _client
            .post(
              Uri.parse(mirror),
              body: {'data': query},
              headers: {'User-Agent': 'Proximo/1.0 (Flutter app)'},
            )
            .timeout(const Duration(seconds: 25));
        if (response.statusCode == 200) {
          return _parseResponse(response.body, center, category);
        }
        lastError = 'HTTP ${response.statusCode} sur $mirror';
      } catch (e) {
        lastError = e;
      }
    }
    throw OverpassException(
      'Impossible de joindre les serveurs de données. ($lastError)',
    );
  }

  String _buildQuery(LatLng center, PlaceCategory category, int radius) {
    final around =
        '(around:$radius,${center.latitude},${center.longitude})';
    final clauses =
        category.overpassFilters.map((f) => '$f$around;').join('\n');
    return '''
[out:json][timeout:25];
(
$clauses
);
out center tags;
''';
  }

  List<Place> _parseResponse(
    String body,
    LatLng center,
    PlaceCategory category,
  ) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final elements = (json['elements'] as List?) ?? const [];

    final seen = <int>{};
    final places = <Place>[];

    for (final raw in elements) {
      final element = raw as Map<String, dynamic>;
      final id = element['id'] as int;
      if (!seen.add(id)) continue;

      // Les "ways" (bâtiments) exposent leur centroïde dans `center`.
      final double? lat =
          (element['lat'] ?? element['center']?['lat'])?.toDouble();
      final double? lon =
          (element['lon'] ?? element['center']?['lon'])?.toDouble();
      if (lat == null || lon == null) continue;

      final tags = ((element['tags'] as Map?) ?? const {})
          .map((k, v) => MapEntry(k.toString(), v.toString()));
      final name = tags['name'] ?? tags['brand'];
      if (name == null || name.isEmpty) continue;

      final distance = Geolocator.distanceBetween(
        center.latitude,
        center.longitude,
        lat,
        lon,
      );

      places.add(Place(
        id: id,
        name: name,
        position: LatLng(lat, lon),
        category: category == PlaceCategory.tout
            ? _inferCategory(tags)
            : category,
        distanceMeters: distance,
        tags: tags,
      ));
    }

    places.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return places;
  }

  /// Déduit la catégorie d'affichage à partir des tags OSM
  /// pour la recherche "Tout".
  PlaceCategory _inferCategory(Map<String, String> tags) {
    final amenity = tags['amenity'];
    final shop = tags['shop'];
    final cuisine = (tags['cuisine'] ?? '').toLowerCase();

    if (cuisine.contains('kebab') || cuisine.contains('turkish')) {
      return PlaceCategory.kebab;
    }
    switch (amenity) {
      case 'cafe':
        return PlaceCategory.cafe;
      case 'restaurant':
        return PlaceCategory.restaurant;
      case 'fast_food':
        return PlaceCategory.fastFood;
      case 'pharmacy':
        return PlaceCategory.pharmacie;
      case 'bank':
      case 'atm':
        return PlaceCategory.banque;
      case 'fuel':
        return PlaceCategory.essence;
    }
    switch (shop) {
      case 'supermarket':
      case 'convenience':
        return PlaceCategory.supermarche;
      case 'bakery':
        return PlaceCategory.boulangerie;
    }
    return PlaceCategory.tout;
  }
}

class OverpassException implements Exception {
  OverpassException(this.message);
  final String message;

  @override
  String toString() => message;
}
