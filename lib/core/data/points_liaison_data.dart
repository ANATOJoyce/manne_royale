import 'package:manne_royale/core/services/geocoding_service.dart';

class ZoneLiaison {
  final String nom;
  final List<AddressResult> points;

  const ZoneLiaison({required this.nom, required this.points});
}

// Données de démonstration.
// Les coordonnées devront être vérifiées avant utilisation réelle.
const List<ZoneLiaison> pointsLiaisonParZone = [
  ZoneLiaison(
    nom: 'ADIDOGOMÉ',
    points: [
      AddressResult(
        name: 'Carrefour Y',
        address: 'Carrefour Y, Adidogomé, Lomé',
        latitude: 6.2010,
        longitude: 1.1600,
      ),
      AddressResult(
        name: 'Marché d’Adidogomé',
        address: 'Marché d’Adidogomé, Lomé',
        latitude: 6.2050,
        longitude: 1.1650,
      ),
      AddressResult(
        name: 'Station Sanol',
        address: 'Station Sanol, Adidogomé, Lomé',
        latitude: 6.1980,
        longitude: 1.1550,
      ),
    ],
  ),

  ZoneLiaison(
    nom: 'AGOÈ',
    points: [
      AddressResult(
        name: 'Carrefour Agoè',
        address: 'Carrefour Agoè, Lomé',
        latitude: 6.2500,
        longitude: 1.2000,
      ),
      AddressResult(
        name: 'Marché d’Agoè',
        address: 'Marché d’Agoè, Lomé',
        latitude: 6.2530,
        longitude: 1.2050,
      ),
    ],
  ),

  ZoneLiaison(
    nom: 'TOKOIN',
    points: [
      AddressResult(
        name: 'Carrefour 2 Lions',
        address: 'Carrefour 2 Lions, Tokoin, Lomé',
        latitude: 6.1770,
        longitude: 1.2150,
      ),
      AddressResult(
        name: 'Tokoin Trésor',
        address: 'Tokoin Trésor, Lomé',
        latitude: 6.1800,
        longitude: 1.2200,
      ),
    ],
  ),

  ZoneLiaison(
    nom: 'BÈ',
    points: [
      AddressResult(
        name: 'Marché de Bè',
        address: 'Marché de Bè, Lomé',
        latitude: 6.1310,
        longitude: 1.2500,
      ),
      AddressResult(
        name: 'Carrefour Bè',
        address: 'Carrefour Bè, Lomé',
        latitude: 6.1350,
        longitude: 1.2450,
      ),
    ],
  ),
];
