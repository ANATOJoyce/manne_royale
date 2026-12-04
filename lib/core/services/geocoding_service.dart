import 'dart:convert';

import 'package:http/http.dart' as http;

class AddressResult {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const AddressResult({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

class GeocodingService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  static Future<List<AddressResult>> searchAddress(String query) async {
    if (query.trim().length < 3) return [];

    final uri = Uri.parse('$_baseUrl/search').replace(
      queryParameters: {
        'q': '$query, Lomé, Togo',
        'format': 'jsonv2',
        'addressdetails': '1',
        'limit': '5',
      },
    );

    final response = await http.get(
      uri,
      headers: {'User-Agent': 'LaManneRoyale/1.0', 'Accept-Language': 'fr'},
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur de recherche d’adresse');
    }

    final List data = jsonDecode(response.body);

    return data.map((item) {
      return AddressResult(
        name: item['name'] ?? 'Lieu sélectionné',
        address: item['display_name'] ?? '',
        latitude: double.parse(item['lat']),
        longitude: double.parse(item['lon']),
      );
    }).toList();
  }

  static Future<AddressResult> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse('$_baseUrl/reverse').replace(
      queryParameters: {
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'format': 'jsonv2',
        'addressdetails': '1',
      },
    );

    final response = await http.get(
      uri,
      headers: {'User-Agent': 'LaManneRoyale/1.0', 'Accept-Language': 'fr'},
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de retrouver cette adresse');
    }

    final data = jsonDecode(response.body);

    return AddressResult(
      name: data['name'] ?? 'Position sélectionnée',
      address: data['display_name'] ?? '',
      latitude: latitude,
      longitude: longitude,
    );
  }
}
