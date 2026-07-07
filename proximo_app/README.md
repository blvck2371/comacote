# Proximo 📍

**Tout ce qui compte, près de toi.**

Application mobile Flutter pour localiser instantanément les commerces autour de soi — kebabs, supermarchés (Franprix & co), cafés, restaurants, boulangeries, pharmacies, banques, stations essence — avec des **distances fiables** calculées depuis ta position GPS réelle.

## ✨ Fonctionnalités

- **Données réelles et à jour** via l'API [Overpass](https://overpass-api.de/) (OpenStreetMap) — aucune clé API nécessaire, bascule automatique entre 3 miroirs en cas de panne.
- **Géolocalisation GPS haute précision** (geolocator) avec gestion complète des permissions.
- **Distances fiables** : calcul haversine au mètre près + estimation du temps de marche.
- **10 catégories** de commerces avec filtres OSM dédiés (le kebab a même son filtre `cuisine=kebab|turkish` 🥙).
- **Rayon de recherche ajustable** : 500 m, 1 km, 2 km, 5 km.
- **Vue liste + vue carte** interactive (tuiles OpenStreetMap) avec marqueurs tapables.
- **Fiche détail** : mini-carte, adresse, horaires d'ouverture, téléphone, site web, bouton itinéraire (ouvre Google Maps en mode piéton).
- **Design & motion design soignés** :
  - Splash screen avec logo à rebond élastique.
  - Effet *bounce* tactile sur tous les éléments interactifs (widget `Bouncy` + retour haptique).
  - Apparition en cascade des cartes et catégories (`flutter_animate`).
  - Animation *radar* pendant la localisation.
  - Squelettes *shimmer* pendant le chargement.
  - Transitions Hero et pages en fondu/glissement.
  - Typographie Plus Jakarta Sans, ombres douces, rayons généreux.

## 🚀 Lancer l'application

```bash
cd proximo_app
flutter pub get
flutter run
```

## 🧪 Tests

```bash
flutter test      # tests unitaires (formatage distances, adresses, temps de marche)
flutter analyze   # analyse statique
```

## 🏗️ Architecture

```
lib/
├── main.dart                       # Point d'entrée + thème
├── models/
│   ├── place.dart                  # Modèle commerce (distance, tags OSM)
│   └── place_category.dart         # Catégories + filtres Overpass QL
├── services/
│   ├── location_service.dart       # GPS + permissions
│   └── overpass_service.dart       # API Overpass avec miroirs de secours
├── screens/
│   ├── splash_screen.dart          # Lancement animé
│   ├── home_screen.dart            # Recherche, liste, carte, rayon
│   └── place_detail_screen.dart    # Fiche commerce + itinéraire
├── theme/app_theme.dart            # Design system
└── widgets/                        # Bouncy, radar, cartes, shimmer, sélecteurs
```

## 📡 Pourquoi Overpass / OpenStreetMap ?

- Données **communautaires mises à jour en continu**, très riches en France (enseignes, horaires, téléphones).
- **Gratuit, sans clé API ni quota facturé** — l'app fonctionne immédiatement.
- Couverture mondiale : idéale quand on se déplace de ville en ville.
