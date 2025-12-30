import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

class Kotkab {
  final String id;
  final String country;
  final String provinceName;
  final String name;
  final String type;
  final String engType;
  final String cc;
  final String hasc;
  final List<List<LatLng>> coordinates;

  Kotkab({
    required this.id,
    required this.country,
    required this.provinceName,
    required this.name,
    required this.type,
    required this.engType,
    required this.cc,
    required this.hasc,
    required this.coordinates,
  });

  factory Kotkab.fromJson(Map<String, dynamic> json) {
    final properties = json['properties'] as Map<String, dynamic>;
    final geometry = json['geometry'] as Map<String, dynamic>;
    
    final coordinates = <List<LatLng>>[];
    final coords = geometry['coordinates'] as List;
    
    try {
      if (geometry['type'] == 'Polygon') {
        // Polygon: [[[lon, lat], [lon, lat], ...]]
        final outerRing = coords[0] as List;
        final polygon = <LatLng>[];
        for (final coord in outerRing) {
          final c = coord as List;
          final lon = (c[0] as num).toDouble();
          final lat = (c[1] as num).toDouble();
          polygon.add(LatLng(lat, lon));
        }
        coordinates.add(polygon);
      } else if (geometry['type'] == 'MultiPolygon') {
        // MultiPolygon: [[[[lon, lat], ...]], [[[lon, lat], ...]]]
        for (final polygonData in coords) {
          final outerRing = (polygonData as List)[0] as List;
          final polygon = <LatLng>[];
          for (final coord in outerRing) {
            final c = coord as List;
            final lon = (c[0] as num).toDouble();
            final lat = (c[1] as num).toDouble();
            polygon.add(LatLng(lat, lon));
          }
          coordinates.add(polygon);
        }
      }
    } catch (e) {
      print('Error parsing coordinates for ${properties['NAME_2']}: $e');
    }
    
    return Kotkab(
      id: properties['ID_2'] as String? ?? '',
      country: properties['COUNTRY'] as String? ?? '',
      provinceName: properties['NAME_1'] as String? ?? '',
      name: properties['NAME_2'] as String? ?? '',
      type: properties['TYPE_2'] as String? ?? '',
      engType: properties['ENGTYPE_2'] as String? ?? '',
      cc: properties['CC_2'] as String? ?? '',
      hasc: properties['HASC_2'] as String? ?? '',
      coordinates: coordinates,
    );
  }

  static List<Kotkab> parseGeoJson(String jsonString) {
    final geoJson = jsonDecode(jsonString) as Map<String, dynamic>;
    final features = geoJson['features'] as List;
    
    return features.map((feature) {
      return Kotkab.fromJson(feature as Map<String, dynamic>);
    }).toList();
  }

  // Get center point of kotkab
  LatLng get center {
    if (coordinates.isEmpty || coordinates.first.isEmpty) {
      return const LatLng(0, 0);
    }
    
    double totalLat = 0;
    double totalLon = 0;
    int count = 0;
    
    for (final polygon in coordinates) {
      for (final point in polygon) {
        totalLat += point.latitude;
        totalLon += point.longitude;
        count++;
      }
    }
    
    return LatLng(totalLat / count, totalLon / count);
  }
}

class KotkabService {
  static final Map<String, List<Kotkab>> _cachedKotkabs = {};
  
  // Map province names to their simplified GeoJSON file names
  static final Map<String, String> _provinceFileMapping = {
    'Aceh': 'aceh-kotkab.geojson',
    'Sumatera Utara': 'sumatera-utara-kotkab.geojson',
    'Sumatera Barat': 'sumatera-barat-kotkab.geojson',
    'Riau': 'riau-kotkab.geojson',
    'Kepulauan Riau': 'kepulauan-riau-kotkab.geojson',
    'Kep. Riau': 'kepulauan-riau-kotkab.geojson', // Abbreviated form
    'Jambi': 'jambi-kotkab.geojson',
    'Bengkulu': 'bengkulu-kotkab.geojson',
    'Sumatera Selatan': 'sumatera-selatan-kotkab.geojson',
    'Lampung': 'lampung-kotkab.geojson',
    'Kepulauan Bangka Belitung': 'bangka-belitung-kotkab.geojson',
    'Bangka Belitung': 'bangka-belitung-kotkab.geojson',
  };
  
  static Future<List<Kotkab>> loadKotkabsForProvince(String provinceName) async {
    // Check cache first
    if (_cachedKotkabs.containsKey(provinceName)) {
      return _cachedKotkabs[provinceName]!;
    }
    
    final fileName = _provinceFileMapping[provinceName];
    if (fileName == null) {
      print('Province file mapping not found for: $provinceName');
      return [];
    }
    
    try {
      final geoJsonPath = 'assets/geojson/$fileName';
      final jsonString = await rootBundle.loadString(geoJsonPath);
      final kotkabs = Kotkab.parseGeoJson(jsonString);
      
      print('Loaded ${kotkabs.length} kotkabs for $provinceName from $fileName');
      
      // Cache the results
      _cachedKotkabs[provinceName] = kotkabs;
      
      return kotkabs;
    } catch (e) {
      print('Error loading kotkabs for $provinceName: $e');
      return [];
    }
  }
  
  
  static Kotkab? findKotkabByName(String kotkabName, String provinceName, List<Kotkab> kotkabs) {
    // Normalize names for comparison
    final normalizedSearch = kotkabName.toLowerCase().trim();
    
    // Try exact match first
    for (final kotkab in kotkabs) {
      if (kotkab.name.toLowerCase() == normalizedSearch) {
        return kotkab;
      }
    }
    
    // Try partial match
    for (final kotkab in kotkabs) {
      if (kotkab.name.toLowerCase().contains(normalizedSearch) ||
          normalizedSearch.contains(kotkab.name.toLowerCase())) {
        return kotkab;
      }
    }
    
    print('Kotkab not found: $kotkabName in $provinceName');
    return null;
  }
}
