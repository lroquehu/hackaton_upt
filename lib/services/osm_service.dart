import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/place.dart';

class OsmService {
  Future<List<TouristPlace>> getNearbyPlaces(double lat, double lon, {String category = 'tourism'}) async {
    final url = Uri.parse('https://overpass-api.de/api/interpreter');
    
    // Mapeo de categorías a tags de OSM
    String osmTag = category == 'Restaurantes' ? 'amenity"="restaurant' : 
                   category == 'Parques' ? 'leisure"="park' : 
                   category == 'Museos' ? 'tourism"="museum' : 'tourism';

    final query = """
    [out:json][timeout:25];
    (
      node["$osmTag"](around:2000, $lat, $lon);
      way["$osmTag"](around:2000, $lat, $lon);
    );
    out center;
    """;

    try {
      final response = await http.post(url, body: query);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List elements = data['elements'];

        return elements.map((e) {
          double pLat = e['lat'] ?? e['center']['lat'];
          double pLon = e['lon'] ?? e['center']['lon'];
          double distanceInMeters = Geolocator.distanceBetween(lat, lon, pLat, pLon);

          return TouristPlace(
            id: e['id'].toString(),
            name: e['tags']['name'] ?? 'Lugar sin nombre',
            description: e['tags']['description'] ?? e['tags']['tourism'] ?? e['tags']['amenity'] ?? 'Atractivo',
            imageUrl: _getImageForCategory(category),
            latitude: pLat,
            longitude: pLon,
            rating: 4.2,
            distance: distanceInMeters,
          );
        }).toList();
      }
    } catch (e) {
      print('Error OSM: $e');
    }
    return [];
  }

  String _getImageForCategory(String cat) {
    if (cat == 'Restaurantes') return 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400';
    if (cat == 'Parques') return 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400';
    return 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=400';
  }
}
