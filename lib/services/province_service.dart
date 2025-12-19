import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

class Province {
  final String kodeProv;
  final String name;
  final List<List<LatLng>> coordinates;

  Province({
    required this.kodeProv,
    required this.name,
    required this.coordinates,
  });

  factory Province.fromJson(Map<String, dynamic> json) {
    final properties = json['properties'] as Map<String, dynamic>;
    final geometry = json['geometry'] as Map<String, dynamic>;
    
    final coordinates = <List<LatLng>>[];
    final coords = geometry['coordinates'] as List;
    
    try {
      if (geometry['type'] == 'Polygon') {
        // Polygon: [[[lon, lat], [lon, lat], ...]]
        // coords[0] is the outer ring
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
      print('Error parsing coordinates for ${properties['PROVINSI']}: $e');
    }
    
    return Province(
      kodeProv: properties['KODE_PROV'] as String,
      name: properties['PROVINSI'] as String,
      coordinates: coordinates,
    );
  }

  static List<Province> parseGeoJson(String jsonString) {
    final geoJson = jsonDecode(jsonString) as Map<String, dynamic>;
    final features = geoJson['features'] as List;
    
    return features.map((feature) {
      return Province.fromJson(feature as Map<String, dynamic>);
    }).toList();
  }

  // Get center point of province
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

class ProvinceService {
  static List<Province>? _provinces;
  
  static Future<List<Province>> loadProvinces() async {
    if (_provinces != null) {
      return _provinces!;
    }
    
    try {
      final String jsonString = await rootBundle.loadString('assets/data/38 Provinsi Indonesia - Provinsi.json');
      _provinces = Province.parseGeoJson(jsonString);
      print('Loaded ${_provinces!.length} provinces from GeoJSON');
      
      // Print Sumatra provinces for debugging
      final sumatraProvinces = _provinces!.where((p) => 
        p.name.toLowerCase().contains('sumatera') ||
        p.name.toLowerCase().contains('aceh') ||
        p.name.toLowerCase().contains('riau') ||
        p.name.toLowerCase().contains('jambi') ||
        p.name.toLowerCase().contains('bengkulu') ||
        p.name.toLowerCase().contains('lampung') ||
        p.name.toLowerCase().contains('bangka')
      ).toList();
      
      print('Sumatra provinces found:');
      for (final p in sumatraProvinces) {
        print('  - ${p.name} (${p.kodeProv}) - ${p.coordinates.length} polygons');
      }
      
      return _provinces!;
    } catch (e) {
      print('Error loading provinces: $e');
      return [];
    }
  }
  
  static Province? findProvinceByCode(String kodeProv) {
    if (_provinces == null) return null;
    
    try {
      return _provinces!.firstWhere(
        (province) => province.kodeProv == kodeProv,
      );
    } catch (e) {
      return null;
    }
  }
  
  static Province? findProvinceByName(String name) {
    if (_provinces == null) return null;
    
    // Mapping from app province names to GeoJSON PROVINSI names
    // Fokus pada provinsi Sumatra
    final Map<String, String> nameMapping = {
      'Aceh': 'Aceh',
      'Sumatera Utara': 'Sumatera Utara',
      'Sumatera Barat': 'Sumatera Barat',
      'Riau': 'Riau',
      'Kep. Riau': 'Kepulauan Riau',
      'Kepulauan Riau': 'Kepulauan Riau',
      'Jambi': 'Jambi',
      'Bengkulu': 'Bengkulu',
      'Sumatera Selatan': 'Sumatera Selatan',
      'Lampung': 'Lampung',
      'Bangka Belitung': 'Kepulauan Bangka Belitung',
      'Kepulauan Bangka Belitung': 'Kepulauan Bangka Belitung',
    };
    
    // Try mapped name first, then original name
    final searchName = nameMapping[name] ?? name;
    
    try {
      return _provinces!.firstWhere(
        (province) => province.name.toLowerCase() == searchName.toLowerCase(),
      );
    } catch (e) {
      // If exact match fails, try partial match
      try {
        return _provinces!.firstWhere(
          (province) => province.name.toLowerCase().contains(searchName.toLowerCase()) ||
                        searchName.toLowerCase().contains(province.name.toLowerCase()),
        );
      } catch (e) {
        print('Province not found: $name (searched as: $searchName)');
        return null;
      }
    }
  }
}
