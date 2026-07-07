import 'package:flutter/material.dart';

/// Catégories de commerces recherchables, chacune mappée sur des
/// filtres Overpass (OpenStreetMap) réels.
enum PlaceCategory {
  tout(
    label: 'Tout',
    emoji: '✨',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF6C5CE7),
    overpassFilters: [
      'node["shop"]',
      'node["amenity"~"^(restaurant|fast_food|cafe|bar|pharmacy|bank|atm|fuel)\$"]',
      'way["shop"]',
      'way["amenity"~"^(restaurant|fast_food|cafe|bar|pharmacy|bank|atm|fuel)\$"]',
    ],
  ),
  kebab(
    label: 'Kebab',
    emoji: '🥙',
    icon: Icons.kebab_dining_rounded,
    color: Color(0xFFE17055),
    overpassFilters: [
      'node["amenity"="fast_food"]["cuisine"~"kebab|turkish",i]',
      'way["amenity"="fast_food"]["cuisine"~"kebab|turkish",i]',
      'node["name"~"kebab|kebap",i]["amenity"]',
    ],
  ),
  supermarche(
    label: 'Supermarché',
    emoji: '🛒',
    icon: Icons.shopping_cart_rounded,
    color: Color(0xFF00B894),
    overpassFilters: [
      'node["shop"~"^(supermarket|convenience)\$"]',
      'way["shop"~"^(supermarket|convenience)\$"]',
    ],
  ),
  cafe(
    label: 'Café',
    emoji: '☕',
    icon: Icons.local_cafe_rounded,
    color: Color(0xFF8D6E63),
    overpassFilters: [
      'node["amenity"="cafe"]',
      'way["amenity"="cafe"]',
    ],
  ),
  restaurant(
    label: 'Restaurant',
    emoji: '🍽️',
    icon: Icons.restaurant_rounded,
    color: Color(0xFFD63031),
    overpassFilters: [
      'node["amenity"="restaurant"]',
      'way["amenity"="restaurant"]',
    ],
  ),
  fastFood(
    label: 'Fast-food',
    emoji: '🍔',
    icon: Icons.lunch_dining_rounded,
    color: Color(0xFFFDAA2B),
    overpassFilters: [
      'node["amenity"="fast_food"]',
      'way["amenity"="fast_food"]',
    ],
  ),
  boulangerie(
    label: 'Boulangerie',
    emoji: '🥖',
    icon: Icons.bakery_dining_rounded,
    color: Color(0xFFE84393),
    overpassFilters: [
      'node["shop"="bakery"]',
      'way["shop"="bakery"]',
    ],
  ),
  pharmacie(
    label: 'Pharmacie',
    emoji: '💊',
    icon: Icons.local_pharmacy_rounded,
    color: Color(0xFF00CEC9),
    overpassFilters: [
      'node["amenity"="pharmacy"]',
      'way["amenity"="pharmacy"]',
    ],
  ),
  banque(
    label: 'Banque / DAB',
    emoji: '🏧',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF0984E3),
    overpassFilters: [
      'node["amenity"~"^(bank|atm)\$"]',
      'way["amenity"="bank"]',
    ],
  ),
  essence(
    label: 'Essence',
    emoji: '⛽',
    icon: Icons.local_gas_station_rounded,
    color: Color(0xFF636E72),
    overpassFilters: [
      'node["amenity"="fuel"]',
      'way["amenity"="fuel"]',
    ],
  );

  const PlaceCategory({
    required this.label,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.overpassFilters,
  });

  final String label;
  final String emoji;
  final IconData icon;
  final Color color;

  /// Clauses Overpass QL (sans le rayon, ajouté dynamiquement).
  final List<String> overpassFilters;
}
