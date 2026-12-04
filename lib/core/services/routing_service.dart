import 'dart:convert';

import 'package:http/http.dart' as http;

class RouteResult {
  final List<List<double>> coordinates;
  final double distance;
  final double duration;

  const RouteResult({
    required this.coordinates,
    required this.distance,
    required this.duration,
  });
}

class RoutingService {
  static Future<RouteResult> getRoute({
    required double startLongitude,
    required double startLatitude,
    required double endLongitude,
    required double endLatitude,
  }) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '$startLongitude,$startLatitude;'
      '$endLongitude,$endLatitude'
      '?overview=full&geometries=geojson',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erreur de connexion au serveur OSRM');
    }

    final data = jsonDecode(response.body);

    if (data['code'] != 'Ok' || data['routes'].isEmpty) {
      throw Exception('Aucun itinéraire trouvé');
    }

    final route = data['routes'][0];

    final coordinates = (route['geometry']['coordinates'] as List)
        .map<List<double>>(
          (point) => [
            (point[0] as num).toDouble(),
            (point[1] as num).toDouble(),
          ],
        )
        .toList();

    return RouteResult(
      coordinates: coordinates,
      distance: (route['distance'] as num).toDouble(),
      duration: (route['duration'] as num).toDouble(),
    );
  }
}
