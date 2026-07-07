import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'package:proximo/models/place.dart';
import 'package:proximo/models/place_category.dart';

void main() {
  group('Place', () {
    Place makePlace(double distance, {Map<String, String> tags = const {}}) =>
        Place(
          id: 1,
          name: 'Test',
          position: const LatLng(48.85, 2.35),
          category: PlaceCategory.kebab,
          distanceMeters: distance,
          tags: tags,
        );

    test('formate les distances < 1 km en mètres', () {
      expect(makePlace(350).distanceLabel, '350 m');
      expect(makePlace(999.4).distanceLabel, '999 m');
    });

    test('formate les distances >= 1 km avec virgule française', () {
      expect(makePlace(1200).distanceLabel, '1,2 km');
      expect(makePlace(5000).distanceLabel, '5,0 km');
    });

    test('estime le temps de marche à 4,8 km/h', () {
      expect(makePlace(80).walkTimeLabel, '1 min');
      expect(makePlace(800).walkTimeLabel, '10 min');
    });

    test('construit une adresse lisible depuis les tags OSM', () {
      final place = makePlace(100, tags: {
        'addr:housenumber': '12',
        'addr:street': 'Rue de la Paix',
        'addr:city': 'Paris',
      });
      expect(place.address, '12 Rue de la Paix, Paris');
    });

    test('déduit un sous-titre depuis la cuisine', () {
      final place = makePlace(100, tags: {'cuisine': 'kebab;turkish_pizza'});
      expect(place.subtitle, 'kebab · turkish pizza');
    });
  });
}
