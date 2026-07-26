import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationResult {
  final String displayName;
  final String shortName;
  final double lat;
  final double lng;
  final String type;

  LocationResult({
    required this.displayName,
    required this.shortName,
    required this.lat,
    required this.lng,
    required this.type,
  });

  factory LocationResult.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>? ?? {};

    // Build a short readable name: city or town or village or road
    final short = address['city']
        ?? address['town']
        ?? address['village']
        ?? address['suburb']
        ?? address['road']
        ?? (json['display_name'] as String).split(',').first;

    return LocationResult(
      displayName: json['display_name'] ?? '',
      shortName:   short,
      lat:         double.tryParse(json['lat'].toString()) ?? 0.0,
      lng:         double.tryParse(json['lon'].toString()) ?? 0.0,
      type:        json['type'] ?? '',
    );
  }
}

class LocationSearchService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org/search';

  /// Search for places using OpenStreetMap Nominatim.
  /// Returns up to 5 results. Restricted to India.
  static Future<List<LocationResult>> search(String query) async {
    if (query.trim().length < 2) return [];

    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'q':               query.trim(),
      'format':          'json',
      'addressdetails':  '1',
      'limit':           '5',
      'countrycodes':    'in',
      'accept-language': 'en',
    });

    try {
      final response = await http.get(uri, headers: {
        'User-Agent': 'SmartRouteIndia/1.0',
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => LocationResult.fromJson(e)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
