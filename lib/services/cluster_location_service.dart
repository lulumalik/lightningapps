import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../models/prediction_result.dart';

/// Service untuk mendapatkan lokasi cluster petir berdasarkan danger level
class ClusterLocationService {
  static List<ClusterLocation>? _clusterData;
  static bool _isLoaded = false;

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
  static Future<LocationResult?> getLocationForDangerLevel({
    required DangerLevel dangerLevel,
    required double centerLat,
    required double centerLon,
    required double minLat,
    required double maxLat,
    required double minLon,
    required double maxLon,
  }) async {
    await loadClusterData();

    if (_clusterData == null || _clusterData!.isEmpty) {
      // Fallback: gunakan center provinsi dengan slight random
      return LocationResult(
        latitude: centerLat + (math.Random().nextDouble() - 0.5) * 0.1,
        longitude: centerLon + (math.Random().nextDouble() - 0.5) * 0.1,
      );
    }

    // Convert danger level ke cluster label
    String targetCluster;
    switch (dangerLevel) {
      case DangerLevel.rendah:
        targetCluster = 'rendah';
        break;
      case DangerLevel.sedang:
        targetCluster = 'sedang';
        break;
      case DangerLevel.tinggi:
        targetCluster = 'tinggi';
        break;
    }

    // Filter lokasi yang sesuai dengan cluster dan berada di dalam provinsi
    final matchingLocations = _clusterData!.where((loc) {
      return loc.clusterLabel == targetCluster &&
          loc.latitude >= minLat &&
          loc.latitude <= maxLat &&
          loc.longitude >= minLon &&
          loc.longitude <= maxLon;
    }).toList();

    if (matchingLocations.isEmpty) {
      // Fallback: cari cluster yang sama tanpa batasan provinsi, pilih yang terdekat
      final sameCluster = _clusterData!
          .where((loc) => loc.clusterLabel == targetCluster)
          .toList();

      if (sameCluster.isNotEmpty) {
        // Pilih yang paling dekat dengan center provinsi
        sameCluster.sort((a, b) {
          final distA = _calculateDistance(
            a.latitude, a.longitude,
            centerLat, centerLon,
          );
          final distB = _calculateDistance(
            b.latitude, b.longitude,
            centerLat, centerLon,
          );
          return distA.compareTo(distB);
        });

        return LocationResult(
          latitude: sameCluster.first.latitude,
          longitude: sameCluster.first.longitude,
        );
      }

      // Ultimate fallback
      return LocationResult(
        latitude: centerLat,
        longitude: centerLon,
      );
    }

    // Pilih random dari lokasi yang cocok
    final random = math.Random();
    final selected = matchingLocations[
      random.nextInt(matchingLocations.length)
    ];

    return LocationResult(
      latitude: selected.latitude,
      longitude: selected.longitude,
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
