import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Gère les permissions et la récupération de la position GPS réelle
/// de l'utilisateur avec la meilleure précision disponible.
class LocationService {
  /// Position de secours (Paris, place du Châtelet) utilisée uniquement si
  /// l'utilisateur refuse la géolocalisation, pour que l'app reste utilisable.
  static const LatLng fallback = LatLng(48.8583, 2.3472);

  Future<LatLng> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        'Le GPS est désactivé. Active la localisation pour trouver les commerces autour de toi.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Permission de localisation refusée. Autorise l\'accès dans les réglages.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  }
}

class LocationException implements Exception {
  const LocationException(this.message);
  final String message;

  @override
  String toString() => message;
}
