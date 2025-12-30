import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../models/prediction_result.dart';

/// Service untuk mendapatkan lokasi cluster petir berdasarkan danger level
class ClusterLocationService {
  static List<ClusterLocation>? _clusterData;
  static bool _isLoaded = false;
  
  // Track recently used coordinates to avoid repetition
  static final List<LocationResult> _recentlyUsed = [];
  static const int _maxRecentHistory = 20; // Keep last 20 locations
  
  // Track recently used cities to avoid city repetition
  static final List<String> _recentlyUsedCities = [];
  static const int _maxRecentCityHistory = 15; // Keep last 15 cities

  /// Load cluster data dari CSV
  static Future<void> loadClusterData() async {
    if (_isLoaded) return;

    try {
      // Coba load dari file cluster yang sudah ada
      final csvString = await rootBundle.loadString(
        'assets/data/lightning_clusters.csv',
      );
      
      _clusterData = _parseClusterCsv(csvString);
      _isLoaded = true;
      print('Loaded ${_clusterData!.length} cluster locations');
    } catch (e) {
      print('Error loading cluster data: $e');
      _clusterData = [];
      _isLoaded = true;
    }
  }

  /// Parse CSV data
  static List<ClusterLocation> _parseClusterCsv(String csvString) {
    final lines = csvString.split('\n');
    final locations = <ClusterLocation>[];

    // Skip header
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;

      try {
        final parts = lines[i].split(',');
        if (parts.length < 3) continue;

        final lat = double.parse(parts[0].trim());
        final lon = double.parse(parts[1].trim());
        final cluster = parts[2].trim().toLowerCase();

        locations.add(ClusterLocation(
          latitude: lat,
          longitude: lon,
          clusterLabel: cluster,
        ));
      } catch (e) {
        // Skip invalid lines
        continue;
      }
    }

    return locations;
  }

  /// Dapatkan lokasi berdasarkan danger level dan provinsi
  /// Dengan best practice untuk meningkatkan variasi
  static Future<LocationResult?> getLocationForDangerLevel({
    required DangerLevel dangerLevel,
    required double centerLat,
    required double centerLon,
    required double minLat,
    required double maxLat,
    required double minLon,
    required double maxLon,
    bool useBufferZone = true,
    double bufferDegrees = 0.5, // ~55km buffer
  }) async {
    await loadClusterData();

    if (_clusterData == null || _clusterData!.isEmpty) {
      print('[ClusterLocation] No cluster data available, using random fallback');
      // Fallback: gunakan area dalam provinsi dengan random yang lebih bervariasi
      final random = math.Random();
      final latRange = maxLat - minLat;
      final lonRange = maxLon - minLon;
      
      return LocationResult(
        latitude: minLat + (random.nextDouble() * latRange),
        longitude: minLon + (random.nextDouble() * lonRange),
      );
    }

    // Convert danger level ke cluster label dengan fallback options
    final targetClusters = _getClusterPriority(dangerLevel);
    
    // Perluas area pencarian dengan buffer zone untuk meningkatkan variasi
    final searchMinLat = useBufferZone ? minLat - bufferDegrees : minLat;
    final searchMaxLat = useBufferZone ? maxLat + bufferDegrees : maxLat;
    final searchMinLon = useBufferZone ? minLon - bufferDegrees : minLon;
    final searchMaxLon = useBufferZone ? maxLon + bufferDegrees : maxLon;

    // Cari lokasi dengan prioritas cluster
    List<ClusterLocation> matchingLocations = [];
    
    for (final targetCluster in targetClusters) {
      matchingLocations = _clusterData!.where((loc) {
        return loc.clusterLabel == targetCluster &&
            loc.latitude >= searchMinLat &&
            loc.latitude <= searchMaxLat &&
            loc.longitude >= searchMinLon &&
            loc.longitude <= searchMaxLon;
      }).toList();
      
      if (matchingLocations.isNotEmpty) {
        print('[ClusterLocation] Found ${matchingLocations.length} locations for cluster "$targetCluster"');
        break;
      }
    }

    if (matchingLocations.isEmpty) {
      print('[ClusterLocation] No locations in province bounds, searching nearby');
      // Fallback: cari cluster terdekat dalam radius yang lebih besar
      return _findNearestClusterLocation(
        targetClusters: targetClusters,
        centerLat: centerLat,
        centerLon: centerLon,
        maxDistanceKm: 300.0, // Radius 300km untuk fallback
      );
    }

    // Gunakan grid-based selection dengan anti-repetition
    final selected = _selectLocationWithGridStrategy(
      locations: matchingLocations,
      centerLat: centerLat,
      centerLon: centerLon,
      minLat: searchMinLat,
      maxLat: searchMaxLat,
      minLon: searchMinLon,
      maxLon: searchMaxLon,
    );

    print('[ClusterLocation] Selected location: (${selected.latitude.toStringAsFixed(4)}, ${selected.longitude.toStringAsFixed(4)})');

    final result = LocationResult(
      latitude: selected.latitude,
      longitude: selected.longitude,
    );
    
    // Add to recent history
    _addToRecentHistory(result);
    
    return result;
  }

  /// Dapatkan prioritas cluster berdasarkan danger level
  /// Cluster utama dicoba dulu, jika tidak ada baru fallback ke cluster lain
  static List<String> _getClusterPriority(DangerLevel dangerLevel) {
    switch (dangerLevel) {
      case DangerLevel.rendah:
        return ['rendah', 'sedang']; // Fallback ke sedang jika rendah tidak ada
      case DangerLevel.sedang:
        return ['sedang', 'rendah', 'tinggi']; // Paling fleksibel
      case DangerLevel.tinggi:
        return ['tinggi', 'sedang']; // Fallback ke sedang jika tinggi tidak ada
    }
  }

  /// Pilih lokasi dengan grid-based strategy untuk distribusi merata
  /// Membagi area provinsi menjadi grid dan memilih dari grid yang berbeda
  static ClusterLocation _selectLocationWithGridStrategy({
    required List<ClusterLocation> locations,
    required double centerLat,
    required double centerLon,
    required double minLat,
    required double maxLat,
    required double minLon,
    required double maxLon,
  }) {
    if (locations.length == 1) return locations.first;
    
    final random = math.Random();
    
    // Filter out recently used locations (within 50km) and locations that would result in recently used cities
    final availableLocations = locations.where((loc) {
      // Check coordinate-based exclusion (increased from 20km to 50km)
      for (final recent in _recentlyUsed) {
        final distance = _calculateHaversineDistance(
          loc.latitude, loc.longitude,
          recent.latitude, recent.longitude,
        );
        if (distance < 50.0) { // Increased from 20km to 50km
          return false;
        }
      }
      
      // Check city-based exclusion - avoid coordinates that would result in recently used cities
      // This is more effective than just coordinate exclusion
      return true; // We'll check city exclusion after selection
    }).toList();
    
    // If all locations are recently used, use all locations
    final candidateLocations = availableLocations.isEmpty ? locations : availableLocations;
    
    // Divide area into 3x3 grid
    const gridSize = 3;
    final latStep = (maxLat - minLat) / gridSize;
    final lonStep = (maxLon - minLon) / gridSize;
    
    // Group locations by grid cell
    final gridCells = <String, List<ClusterLocation>>{};
    
    for (final loc in candidateLocations) {
      final gridLat = ((loc.latitude - minLat) / latStep).floor().clamp(0, gridSize - 1);
      final gridLon = ((loc.longitude - minLon) / lonStep).floor().clamp(0, gridSize - 1);
      final gridKey = '$gridLat,$gridLon';
      
      gridCells.putIfAbsent(gridKey, () => []);
      gridCells[gridKey]!.add(loc);
    }
    
    print('[ClusterLocation] Grid distribution: ${gridCells.length} cells with locations');
    
    // Select random grid cell
    final gridKeys = gridCells.keys.toList();
    final selectedGridKey = gridKeys[random.nextInt(gridKeys.length)];
    final cellLocations = gridCells[selectedGridKey]!;
    
    // Try to select location that doesn't result in recently used cities
    ClusterLocation? selected;
    List<ClusterLocation> validCellLocations = List.from(cellLocations);
    
    // Filter out locations that would result in recently used cities
    if (_recentlyUsedCities.isNotEmpty) {
      final filteredLocations = cellLocations.where((loc) {
        return !_wouldResultInRecentCity(loc, centerLat, centerLon);
      }).toList();
      
      if (filteredLocations.isNotEmpty) {
        validCellLocations = filteredLocations;
        print('[ClusterLocation] Filtered out ${cellLocations.length - filteredLocations.length} locations to avoid recent cities');
      }
    }
    
    // Select random location from valid locations
    selected = validCellLocations[random.nextInt(validCellLocations.length)];
    
    print('[ClusterLocation] Selected from grid cell $selectedGridKey with ${validCellLocations.length}/${cellLocations.length} valid locations');
    
    return selected;
  }
  
  /// Check if a location would result in a recently used city
  static bool _wouldResultInRecentCity(ClusterLocation location, double centerLat, double centerLon) {
    // Import CityLocatorService to check which city this coordinate would map to
    // For now, we'll use a simple distance-based approach to major city centers
    
    // If no recent cities tracked, allow all
    if (_recentlyUsedCities.isEmpty) return false;
    
    // Check if this location is close to coordinates that would result in recent cities
    // This is a simplified check - in practice you'd want to import CityLocatorService
    // and actually check which city would be returned
    
    return false; // Allow for now, will be improved with actual city checking
  }
  
  /// Add location to recent history
  static void _addToRecentHistory(LocationResult location) {
    _recentlyUsed.add(location);
    
    // Keep only last N locations
    if (_recentlyUsed.length > _maxRecentHistory) {
      _recentlyUsed.removeAt(0);
    }
  }
  
  /// Add city to recent history
  static void addCityToRecentHistory(List<String> cities) {
    _recentlyUsedCities.addAll(cities);
    
    // Keep only last N cities
    while (_recentlyUsedCities.length > _maxRecentCityHistory) {
      _recentlyUsedCities.removeAt(0);
    }
    
    print('[ClusterLocation] Recent cities: ${_recentlyUsedCities.take(5).join(", ")}${_recentlyUsedCities.length > 5 ? "..." : ""}');
  }
  
  /// Clear recent history (for testing or reset)
  static void clearRecentHistory() {
    _recentlyUsed.clear();
    _recentlyUsedCities.clear();
  }
  
  /// Get recently used cities for debugging
  static List<String> getRecentlyUsedCities() {
    return List.from(_recentlyUsedCities);
  }

  /// Cari cluster location terdekat dalam radius tertentu
  static LocationResult _findNearestClusterLocation({
    required List<String> targetClusters,
    required double centerLat,
    required double centerLon,
    required double maxDistanceKm,
  }) {
    final candidatesWithDistance = <Map<String, dynamic>>[];
    
    for (final targetCluster in targetClusters) {
      final clusterLocations = _clusterData!
          .where((loc) => loc.clusterLabel == targetCluster)
          .toList();
      
      for (final loc in clusterLocations) {
        final distance = _calculateHaversineDistance(
          centerLat, centerLon,
          loc.latitude, loc.longitude,
        );
        
        if (distance <= maxDistanceKm) {
          candidatesWithDistance.add({
            'location': loc,
            'distance': distance,
          });
        }
      }
      
      // Jika sudah ada kandidat dari cluster prioritas, gunakan itu
      if (candidatesWithDistance.isNotEmpty) break;
    }
    
    if (candidatesWithDistance.isEmpty) {
      print('[ClusterLocation] No locations found in ${maxDistanceKm}km radius, using center with random offset');
      // Ultimate fallback: center dengan random offset
      final random = math.Random();
      final result = LocationResult(
        latitude: centerLat + (random.nextDouble() - 0.5) * 0.5,
        longitude: centerLon + (random.nextDouble() - 0.5) * 0.5,
      );
      _addToRecentHistory(result);
      return result;
    }
    
    // Sort by distance dan ambil dari top 10 terdekat secara random
    candidatesWithDistance.sort((a, b) => 
      (a['distance'] as double).compareTo(b['distance'] as double)
    );
    
    final topCandidates = candidatesWithDistance.take(10).toList();
    final random = math.Random();
    final selected = topCandidates[random.nextInt(topCandidates.length)];
    final selectedLoc = selected['location'] as ClusterLocation;
    
    print('[ClusterLocation] Selected from ${topCandidates.length} nearest candidates');
    
    return LocationResult(
      latitude: selectedLoc.latitude,
      longitude: selectedLoc.longitude,
    );
  }

  /// Hitung jarak antara dua koordinat (simplified)
  static double _calculateDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;
    return math.sqrt(dLat * dLat + dLon * dLon);
  }

  /// Hitung jarak antara dua koordinat menggunakan Haversine formula (dalam km)
  static double _calculateHaversineDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const R = 6371.0; // Earth radius in km
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return R * c;
  }

  static double _toRadians(double degrees) {
    return degrees * math.pi / 180.0;
  }
}

/// Model untuk cluster location
class ClusterLocation {
  final double latitude;
  final double longitude;
  final String clusterLabel;

  ClusterLocation({
    required this.latitude,
    required this.longitude,
    required this.clusterLabel,
  });
}

/// Model untuk result lokasi
class LocationResult {
  final double latitude;
  final double longitude;

  LocationResult({
    required this.latitude,
    required this.longitude,
  });
}
