import 'package:flutter/foundation.dart';
import '../models/province.dart';
import '../models/prediction_result.dart';
import '../services/prediction_service.dart';

/// Provider for managing prediction state
class PredictionProvider extends ChangeNotifier {
  final PredictionService _predictionService = PredictionService();

  // Available provinces (Sumatra region)
  final List<Province> _provinces = const [
    Province(
      name: 'Aceh',
      minLat: 2.0129,
      maxLat: 5.9023,
      minLon: 95.0142,
      maxLon: 98.2836,
      centerLat: 4.246,
      centerLon: 96.933,
      avgAmplitude: 21.37,
    ),
    Province(
      name: 'Sumatera Utara',
      minLat: -0.6372,
      maxLat: 4.2995,
      minLon: 97.0625,
      maxLon: 100.4228,
      centerLat: 2.1892,
      centerLon: 99.1703,
      avgAmplitude: 24.94,
    ),
    Province(
      name: 'Sumatera Barat',
      minLat: -4.0136,
      maxLat: 0.9025,
      minLon: 98.6008,
      maxLon: 101.89,
      centerLat: -0.7711,
      centerLon: 100.6202,
      avgAmplitude: 22.11,
    ),
    Province(
      name: 'Riau',
      minLat: -1.1212,
      maxLat: 2.8825,
      minLon: 100.0261,
      maxLon: 103.8079,
      centerLat: 0.4805,
      centerLon: 101.806,
      avgAmplitude: 23.62,
    ),
    Province(
      name: 'Kep. Riau',
      minLat: 0.0000,
      maxLat: 4.5000,
      minLon: 103.8500,
      maxLon: 109.0000,
      centerLat: 1.0000,
      centerLon: 106.4250,
      avgAmplitude: 24.52,
    ),
    Province(
      name: 'Jambi',
      minLat: -2.7671,
      maxLat: -0.7407,
      minLon: 101.1297,
      maxLon: 104.4959,
      centerLat: -1.6632,
      centerLon: 102.8355,
      avgAmplitude: 23.43,
    ),
    Province(
      name: 'Bengkulu',
      minLat: -5.5036,
      maxLat: -2.2783,
      minLon: 101.023,
      maxLon: 103.7572,
      centerLat: -3.513,
      centerLon: 102.2924,
      avgAmplitude: 25.18,
    ),
    Province(
      name: 'Sumatera Selatan',
      minLat: -4.9242,
      maxLat: -1.6263,
      minLon: 102.0691,
      maxLon: 106.188,
      centerLat: -3.2044,
      centerLon: 104.1217,
      avgAmplitude: 22.79,
    ),
    Province(
      name: 'Bangka Belitung',
      minLat: -3.3341,
      maxLat: -1.5041,
      minLon: 106.2000,
      maxLon: 108.8323,
      centerLat: -2.3892,
      centerLon: 107.5162,
      avgAmplitude: 24.25,
    ),
    Province(
      name: 'Lampung',
      minLat: -6.1643,
      maxLat: -3.7263,
      minLon: 103.5737,
      maxLon: 105.9165,
      centerLat: -4.8522,
      centerLon: 105.085,
      avgAmplitude: 23.2,
    ),
  ];

  Province? _selectedProvince;
  DateTime _selectedDate = DateTime.now();
  PredictionResult? _predictionResult;
  bool _isLoading = false;
  String? _error;
  
  // Cache predictions per province for consistency when switching back
  final Map<String, PredictionResult> _predictionCache = {};
  DateTime? _cacheDate; // Track cache date to invalidate on new day

  // Getters
  List<Province> get provinces => _provinces;
  Province? get selectedProvince => _selectedProvince;
  DateTime get selectedDate => _selectedDate;
  PredictionResult? get predictionResult => _predictionResult;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get canPredict => _selectedProvince != null;

  /// Select a province
  void selectProvince(Province? province) {
    _selectedProvince = province;
    
    // Check if we have a cached prediction for this province
    if (province != null && _predictionCache.containsKey(province.name)) {
      // Check if cache is still valid (same day)
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      if (_cacheDate != null && 
          _cacheDate!.year == today.year && 
          _cacheDate!.month == today.month && 
          _cacheDate!.day == today.day) {
        _predictionResult = _predictionCache[province.name];
        print('📦 Using cached prediction for ${province.name}');
      } else {
        // Cache expired (new day), clear it
        _predictionCache.clear();
        _predictionResult = null;
        print('🔄 Cache expired, cleared for new day');
      }
    } else {
      _predictionResult = null;
    }
    
    _error = null;
    notifyListeners();
  }

  /// Select a date
  void selectDate(DateTime date) {
    // Validasi: tidak boleh memilih tanggal yang sudah lewat
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day); // Reset time to start of day
    final selectedDay = DateTime(date.year, date.month, date.day); // Reset time to start of day
    
    if (selectedDay.isBefore(today)) {
      _error = 'Tidak dapat memilih tanggal yang sudah lewat';
      notifyListeners();
      return;
    }
    
    _selectedDate = date;
    _predictionResult = null;
    _error = null;
    notifyListeners();
  }

  /// Run prediction
  Future<void> predict() async {
    if (_selectedProvince == null) {
      _error = 'Silakan pilih provinsi terlebih dahulu';
      notifyListeners();
      return;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Check if we already have a valid cached prediction for this province today
    if (_predictionCache.containsKey(_selectedProvince!.name) &&
        _cacheDate != null &&
        _cacheDate!.year == today.year &&
        _cacheDate!.month == today.month &&
        _cacheDate!.day == today.day) {
      // Use cached prediction
      _predictionResult = _predictionCache[_selectedProvince!.name];
      print('📦 Using cached prediction for ${_selectedProvince!.name} (already predicted today)');
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _predictionResult = await _predictionService.predict(
        province: _selectedProvince!,
        date: today,
      );
      
      // Cache the prediction for this province
      _predictionCache[_selectedProvince!.name] = _predictionResult!;
      _cacheDate = today;
      print('💾 Cached NEW prediction for ${_selectedProvince!.name}');
    } catch (e) {
      _error = 'Terjadi kesalahan: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear prediction result
  void clearResult() {
    _predictionResult = null;
    _error = null;
    notifyListeners();
  }

  /// Reset all selections
  void reset() {
    _selectedProvince = null;
    _selectedDate = DateTime.now();
    _predictionResult = null;
    _error = null;
    _isLoading = false;
    _predictionCache.clear(); // Clear cache on reset
    _cacheDate = null;
    notifyListeners();
  }
  
  /// Clear prediction cache (for manual refresh)
  void clearCache() {
    _predictionCache.clear();
    _cacheDate = null;
    _predictionResult = null;
    print('🗑️ Prediction cache cleared');
    notifyListeners();
  }
}
