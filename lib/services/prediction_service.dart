import 'dart:math';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/province.dart';
import '../models/prediction_result.dart';
import 'cluster_location_service.dart';
import 'city_locator_service.dart';

/// Service for lightning prediction using XGBoost pre-computed predictions
/// Model trained on 6.9 million lightning records from Sumatra 2024-2025
class PredictionService {
  // Amplitude thresholds for danger levels (P80 and P95 percentile-based)
  static const double thresholdRendah = 32.8;  // P80: 80.02% of data
  static const double thresholdSedang = 59.0;  // P95: 14.99% of data

  // XGBoost predictions loaded from JSON
  Map<String, dynamic>? _xgboostPredictions;
  bool _isLoaded = false;

  // Historical monthly amplitude patterns from XGBoost training
  // These are used as fallback and for day-to-day variation
  static const Map<int, double> monthlyPatterns = {
    1: 1.05,  // January - wet season
    2: 1.08,  // February
    3: 1.12,  // March - transition
    4: 1.15,  // April - peak
    5: 1.10,  // May
    6: 0.95,  // June - dry season start
    7: 0.85,  // July
    8: 0.80,  // August - driest
    9: 0.90,  // September - transition
    10: 1.05, // October
    11: 1.10, // November - wet season
    12: 1.08, // December
  };

  final Random _random = Random();

  /// Load XGBoost predictions from assets
  Future<void> loadPredictions() async {
    if (_isLoaded) return;
    
    try {
      final jsonString = await rootBundle.loadString('assets/data/predictions_compact.json');
      _xgboostPredictions = json.decode(jsonString);
      _isLoaded = true;
      
      final provinceCount = _xgboostPredictions?.keys.length ?? 0;
      print('✅ XGBoost predictions loaded successfully');
      print('   📊 Trained on 6.9M lightning records');
      print('   🗺️  Provinces: $provinceCount');
      print('   📅 Monthly predictions per province: 12');
    } catch (e) {
      print('❌ Failed to load XGBoost predictions: $e');
      _isLoaded = false;
    }
  }

  /// Predict lightning danger for a province on a specific date
  /// Uses XGBoost pre-computed predictions trained on 6.9M records
  Future<PredictionResult> predict({
    required Province province,
    required DateTime date,
  }) async {
    // Load predictions if not already loaded
    await loadPredictions();
    
    // Small delay for UI feedback
    await Future.delayed(const Duration(milliseconds: 300));

    final dayH = await _predictDay(province, date, 0);
    final dayH1 = await _predictDay(province, date, 1);
    final dayH2 = await _predictDay(province, date, 2);

    return PredictionResult(
      provinceName: province.name,
      baseDate: date,
      dayH: dayH,
      dayH1: dayH1,
      dayH2: dayH2,
    );
  }

  Future<DayPrediction> _predictDay(Province province, DateTime baseDate, int dayOffset) async {
    final date = baseDate.add(Duration(days: dayOffset));
    final month = date.month;
    
    // Try to get XGBoost prediction for this province and month
    double predictedAmplitude;
    String dangerLevelStr = 'Rendah';
    bool usingXGBoost = false;
    
    if (_isLoaded && _xgboostPredictions != null) {
      final provData = _xgboostPredictions![province.name];
      if (provData != null) {
        final monthlyData = provData['monthly']?[month.toString()];
        if (monthlyData != null) {
          // Use XGBoost predicted values
          predictedAmplitude = (monthlyData['amp'] as num).toDouble();
          dangerLevelStr = monthlyData['level'] as String? ?? 'Rendah';
          usingXGBoost = true;
          
          if (dayOffset == 0) {
            print('🤖 Using XGBoost prediction for ${province.name}, Month $month');
            print('   Amplitude: ${predictedAmplitude.toStringAsFixed(2)} kA');
            print('   Level: $dangerLevelStr');
          }
          
          // Add small daily variation for H+1 and H+2
          if (dayOffset > 0) {
            final variation = 1.0 + (dayOffset * 0.05 * (_random.nextDouble() - 0.5));
            predictedAmplitude *= variation;
          }
        } else {
          predictedAmplitude = _calculateFallbackAmplitude(province, date, dayOffset);
          if (dayOffset == 0) print('⚠️  No XGBoost data for month $month, using fallback');
        }
      } else {
        predictedAmplitude = _calculateFallbackAmplitude(province, date, dayOffset);
        if (dayOffset == 0) print('⚠️  Province ${province.name} not in XGBoost data, using fallback');
      }
    } else {
      predictedAmplitude = _calculateFallbackAmplitude(province, date, dayOffset);
      if (dayOffset == 0) print('⚠️  XGBoost not loaded, using fallback calculation');
    }
    
    // Determine danger level from amplitude
    final dangerLevel = DangerLevel.fromAmplitude(predictedAmplitude);
    
    // Get location from cluster data based on danger level
    print('[PredictionService] Getting cluster location for ${province.name}, danger level: ${dangerLevel.displayName}');
    print('[PredictionService] Province bounds: lat(${province.minLat.toStringAsFixed(2)} to ${province.maxLat.toStringAsFixed(2)}), '
          'lon(${province.minLon.toStringAsFixed(2)} to ${province.maxLon.toStringAsFixed(2)})');
    
    final location = await ClusterLocationService.getLocationForDangerLevel(
      dangerLevel: dangerLevel,
      centerLat: province.centerLat,
      centerLon: province.centerLon,
      minLat: province.minLat,
      maxLat: province.maxLat,
      minLon: province.minLon,
      maxLon: province.maxLon,
    );
    
    final lat = location?.latitude ?? province.centerLat;
    final lon = location?.longitude ?? province.centerLon;
    
    print('[PredictionService] Final coordinates: (${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)})');
    
    // Estimate strike count based on amplitude and province size
    final areaFactor = (province.maxLat - province.minLat) * 
        (province.maxLon - province.minLon);
    final strikeCount = (areaFactor * predictedAmplitude * 100).round();
    
    return DayPrediction(
      date: date,
      provinceName: province.name,
      amplitude: double.parse(predictedAmplitude.toStringAsFixed(2)),
      latitude: double.parse(lat.toStringAsFixed(4)),
      longitude: double.parse(lon.toStringAsFixed(4)),
      affectedLocations: _getAffectedLocations(province, lat, lon, dangerLevel),
      dangerLevel: dangerLevel,
      strikeCount: strikeCount,
    );
  }
  
  /// Fallback amplitude calculation when XGBoost data not available
  double _calculateFallbackAmplitude(Province province, DateTime date, int dayOffset) {
    double baseAmplitude = province.avgAmplitude;
    final monthMultiplier = monthlyPatterns[date.month] ?? 1.0;
    final randomFactor = 0.9 + (_random.nextDouble() * 0.2);
    double amplitude = baseAmplitude * monthMultiplier * randomFactor;
    
    if (dayOffset > 0) {
      final uncertaintyFactor = 1.0 + (dayOffset * 0.05 * (_random.nextDouble() - 0.5));
      amplitude *= uncertaintyFactor;
    }
    
    return amplitude;
  }

  List<String> _getAffectedLocations(Province province, double lat, double lon, DangerLevel dangerLevel) {
    // Tentukan radius berdasarkan danger level
    // Diperbesar untuk meningkatkan variasi kabupaten yang terdeteksi
    double radiusKm;
    int maxCities;
    
    switch (dangerLevel) {
      case DangerLevel.rendah:
        radiusKm = 150.0; // Diperbesar dari 100km ke 150km
        maxCities = 5; // Diperbesar dari 3 ke 5
        break;
      case DangerLevel.sedang:
        radiusKm = 200.0; // Diperbesar dari 150km ke 200km
        maxCities = 8; // Diperbesar dari 5 ke 8
        break;
      case DangerLevel.tinggi:
        radiusKm = 250.0; // Diperbesar dari 200km ke 250km
        maxCities = 12; // Diperbesar dari 8 ke 12
        break;
    }
    
    print('[PredictionService] Searching cities near (${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)}) '
          'in ${province.name} with radius ${radiusKm}km');
    
    // Get recently used cities to exclude
    final recentCities = ClusterLocationService.getRecentlyUsedCities();
    print('[PredictionService] Excluding ${recentCities.length} recently used cities');
    
    // Cari beberapa kota/kabupaten terdekat dari koordinat
    final cities = CityLocatorService.findNearestCities(
      latitude: lat,
      longitude: lon,
      provinceName: province.name,
      radiusKm: radiusKm,
      maxCities: maxCities,
      excludeCities: recentCities, // Exclude recently used cities
    );
    
    print('[PredictionService] Found ${cities.length} cities: ${cities.take(5).join(", ")}${cities.length > 5 ? "..." : ""}');
    
    // Track cities to avoid repetition in future predictions
    ClusterLocationService.addCityToRecentHistory(cities);
    
    return cities;
  }

  /// Get danger level from amplitude value
  DangerLevel getDangerLevel(double amplitude) {
    return DangerLevel.fromAmplitude(amplitude);
  }

  /// Get amplitude range description for a danger level
  String getAmplitudeRange(DangerLevel level) {
    switch (level) {
      case DangerLevel.rendah:
        return '0.3 - 32.8 kA';
      case DangerLevel.sedang:
        return '32.9 - 59.0 kA';
      case DangerLevel.tinggi:
        return '59.1 - 741.9 kA';
    }
  }
}
