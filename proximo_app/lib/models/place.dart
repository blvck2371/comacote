import 'package:latlong2/latlong.dart';

import 'place_category.dart';

/// Un commerce / point d'intérêt renvoyé par l'API Overpass.
class Place {
  Place({
    required this.id,
    required this.name,
    required this.position,
    required this.category,
    required this.distanceMeters,
    this.tags = const {},
  });

  final int id;
  final String name;
  final LatLng position;
  final PlaceCategory category;

  /// Distance à vol d'oiseau (haversine) depuis la position de l'utilisateur.
  final double distanceMeters;

  /// Tags OSM bruts (horaires, téléphone, site web, cuisine...).
  final Map<String, String> tags;

  String? get openingHours => tags['opening_hours'];
  String? get phone => tags['phone'] ?? tags['contact:phone'];
  String? get website => tags['website'] ?? tags['contact:website'];
  String? get cuisine => tags['cuisine'];
  String? get brand => tags['brand'];

  String get address {
    final number = tags['addr:housenumber'];
    final street = tags['addr:street'];
    final city = tags['addr:city'];
    final parts = <String>[
      if (number != null && street != null) '$number $street'
      else if (street != null) street,
      if (city != null) city,
    ];
    return parts.join(', ');
  }

  /// Sous-titre lisible : type de commerce déduit des tags OSM.
  String get subtitle {
    if (cuisine != null) {
      return cuisine!
          .split(';')
          .map((c) => c.trim().replaceAll('_', ' '))
          .join(' · ');
    }
    final shop = tags['shop'];
    if (shop != null) return shop.replaceAll('_', ' ');
    final amenity = tags['amenity'];
    if (amenity != null) return amenity.replaceAll('_', ' ');
    return category.label;
  }

  /// Distance formatée de façon fiable ("350 m" / "1,2 km").
  String get distanceLabel {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    final km = distanceMeters / 1000;
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  /// Estimation du temps de marche (vitesse moyenne 4,8 km/h).
  String get walkTimeLabel {
    final minutes = (distanceMeters / 80).ceil();
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}h${m.toString().padLeft(2, '0')}';
  }

  Place copyWith({double? distanceMeters, PlaceCategory? category}) => Place(
        id: id,
        name: name,
        position: position,
        category: category ?? this.category,
        distanceMeters: distanceMeters ?? this.distanceMeters,
        tags: tags,
      );
}
