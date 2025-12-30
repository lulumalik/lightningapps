import 'dart:math' as math;

/// Service untuk mapping koordinat ke nama kota/kabupaten
class CityLocatorService {
  // Data kota/kabupaten di Sumatra dengan koordinat pusat
  static final List<City> _cities = [
    // Aceh (23 Kabupaten + 5 Kota)
    // Kota (5)
    City('Banda Aceh', 5.5483, 95.3238, 'Aceh'),
    City('Sabang', 5.8947, 95.3197, 'Aceh'),
    City('Langsa', 4.4683, 97.9683, 'Aceh'),
    City('Lhokseumawe', 5.1801, 97.1507, 'Aceh'),
    City('Subulussalam', 2.7667, 97.9500, 'Aceh'),
    
    // Kabupaten (23)
    City('Aceh Barat', 4.4500, 96.1500, 'Aceh'),
    City('Aceh Barat Daya', 3.7500, 96.8500, 'Aceh'),
    City('Aceh Besar', 5.4000, 95.5000, 'Aceh'),
    City('Aceh Jaya', 4.6500, 95.6500, 'Aceh'),
    City('Aceh Selatan', 3.2000, 97.5000, 'Aceh'),
    City('Aceh Singkil', 2.4000, 97.7500, 'Aceh'),
    City('Aceh Tamiang', 4.2500, 98.1500, 'Aceh'),
    City('Aceh Tengah', 4.6000, 96.8000, 'Aceh'),
    City('Aceh Tenggara', 3.8000, 97.8000, 'Aceh'),
    City('Aceh Timur', 4.7500, 97.6500, 'Aceh'),
    City('Aceh Utara', 5.0000, 97.0000, 'Aceh'),
    City('Bener Meriah', 4.7500, 96.9000, 'Aceh'),
    City('Bireuen', 5.2000, 96.7000, 'Aceh'),
    City('Gayo Lues', 4.3000, 97.3000, 'Aceh'),
    City('Nagan Raya', 4.1500, 96.5500, 'Aceh'),
    City('Pidie', 5.1500, 95.9500, 'Aceh'),
    City('Pidie Jaya', 5.1000, 96.1500, 'Aceh'),
    City('Simeulue', 2.6000, 96.0000, 'Aceh'),
    
    // Sumatera Utara (25 Kabupaten + 8 Kota)
    // Kota (8)
    City('Medan', 3.5952, 98.6722, 'Sumatera Utara'),
    City('Binjai', 3.6000, 98.4854, 'Sumatera Utara'),
    City('Tebing Tinggi', 3.3281, 99.1628, 'Sumatera Utara'),
    City('Pematang Siantar', 2.9633, 99.0681, 'Sumatera Utara'),
    City('Tanjung Balai', 2.9675, 99.7953, 'Sumatera Utara'),
    City('Sibolga', 1.7425, 98.7792, 'Sumatera Utara'),
    City('Padang Sidempuan', 1.3789, 99.2719, 'Sumatera Utara'),
    City('Gunung Sitoli', 1.2864, 97.6147, 'Sumatera Utara'),
    
    // Kabupaten (25)
    City('Asahan', 2.9833, 99.6167, 'Sumatera Utara'),
    City('Batubara', 3.0500, 99.5167, 'Sumatera Utara'),
    City('Dairi', 2.8833, 98.2333, 'Sumatera Utara'),
    City('Deli Serdang', 3.5333, 98.6667, 'Sumatera Utara'),
    City('Humbang Hasundutan', 2.3167, 98.5000, 'Sumatera Utara'),
    City('Karo', 3.1000, 98.5000, 'Sumatera Utara'),
    City('Labuhanbatu', 2.1500, 100.1000, 'Sumatera Utara'),
    City('Labuhanbatu Selatan', 1.8500, 100.2500, 'Sumatera Utara'),
    City('Labuhanbatu Utara', 2.3500, 99.9000, 'Sumatera Utara'),
    City('Langkat', 3.7833, 98.0833, 'Sumatera Utara'),
    City('Mandailing Natal', 0.7500, 99.2500, 'Sumatera Utara'),
    City('Nias', 1.2000, 97.6000, 'Sumatera Utara'),
    City('Nias Barat', 1.1167, 97.3833, 'Sumatera Utara'),
    City('Nias Selatan', 0.7000, 97.8000, 'Sumatera Utara'),
    City('Nias Utara', 1.4000, 97.1500, 'Sumatera Utara'),
    City('Padang Lawas', 1.2500, 99.7500, 'Sumatera Utara'),
    City('Padang Lawas Utara', 1.5000, 99.5000, 'Sumatera Utara'),
    City('Pakpak Bharat', 2.6167, 98.2500, 'Sumatera Utara'),
    City('Samosir', 2.6500, 98.7000, 'Sumatera Utara'),
    City('Serdang Bedagai', 3.3667, 99.1167, 'Sumatera Utara'),
    City('Simalungun', 2.9500, 99.0000, 'Sumatera Utara'),
    City('Tapanuli Selatan', 1.5500, 99.2000, 'Sumatera Utara'),
    City('Tapanuli Tengah', 1.9167, 98.6667, 'Sumatera Utara'),
    City('Tapanuli Utara', 2.0167, 99.0667, 'Sumatera Utara'),
    City('Toba Samosir', 2.3333, 99.0667, 'Sumatera Utara'),
    
    // Sumatera Barat (12 Kabupaten + 7 Kota)
    // Kota (7)
    City('Padang', -0.9471, 100.4172, 'Sumatera Barat'),
    City('Bukittinggi', -0.3055, 100.3692, 'Sumatera Barat'),
    City('Padang Panjang', -0.4614, 100.4044, 'Sumatera Barat'),
    City('Pariaman', -0.6189, 100.1200, 'Sumatera Barat'),
    City('Payakumbuh', -0.2197, 100.6333, 'Sumatera Barat'),
    City('Sawahlunto', -0.6742, 100.7800, 'Sumatera Barat'),
    City('Solok', -0.7917, 100.6558, 'Sumatera Barat'),
    
    // Kabupaten (12)
    City('Agam', -0.2333, 100.2000, 'Sumatera Barat'),
    City('Dharmasraya', -1.1000, 101.6500, 'Sumatera Barat'),
    City('Kepulauan Mentawai', -2.0833, 99.6500, 'Sumatera Barat'),
    City('Lima Puluh Kota', -0.0167, 100.5167, 'Sumatera Barat'),
    City('Padang Pariaman', -0.6167, 100.1167, 'Sumatera Barat'),
    City('Pasaman', 0.4167, 99.9333, 'Sumatera Barat'),
    City('Pasaman Barat', 0.1833, 99.6167, 'Sumatera Barat'),
    City('Pesisir Selatan', -1.7833, 100.7833, 'Sumatera Barat'),
    City('Sijunjung', -0.6833, 101.0167, 'Sumatera Barat'),
    City('Solok Selatan', -1.4167, 101.3167, 'Sumatera Barat'),
    City('Tanah Datar', -0.4833, 100.5167, 'Sumatera Barat'),
    
    // Riau (10 Kabupaten + 2 Kota)
    // Kota (2)
    City('Pekanbaru', 0.5333, 101.4500, 'Riau'),
    City('Dumai', 1.6667, 101.4500, 'Riau'),
    
    // Kabupaten (10)
    City('Bengkalis', 1.4667, 102.1000, 'Riau'),
    City('Indragiri Hilir', -0.3500, 103.2500, 'Riau'),
    City('Indragiri Hulu', -0.6167, 102.6000, 'Riau'),
    City('Kampar', 0.3500, 101.1500, 'Riau'),
    City('Kuantan Singingi', -0.4667, 101.4667, 'Riau'),
    City('Pelalawan', 0.3167, 102.2500, 'Riau'),
    City('Rokan Hilir', 2.0000, 100.8500, 'Riau'),
    City('Rokan Hulu', 0.8500, 100.4833, 'Riau'),
    City('Siak', 0.8000, 101.9500, 'Riau'),
    City('Meranti', 1.1167, 103.3167, 'Riau'),
    
    // Kepulauan Riau (5 Kabupaten + 2 Kota)
    // Kota (2)
    City('Batam', 1.0456, 104.0305, 'Kepulauan Riau'),
    City('Tanjung Pinang', 0.9167, 104.4500, 'Kepulauan Riau'),
    
    // Kabupaten (5)
    City('Bintan', 1.0000, 104.6000, 'Kepulauan Riau'),
    City('Karimun', 1.0500, 103.4500, 'Kepulauan Riau'),
    City('Kepulauan Anambas', 3.0167, 106.1833, 'Kepulauan Riau'),
    City('Lingga', -0.2000, 104.6167, 'Kepulauan Riau'),
    City('Natuna', 3.9667, 108.2167, 'Kepulauan Riau'),
    
    // Jambi (9 Kabupaten + 2 Kota)
    // Kota (2)
    City('Jambi', -1.6101, 103.6131, 'Jambi'),
    City('Sungai Penuh', -2.0633, 101.3928, 'Jambi'),
    
    // Kabupaten (9)
    City('Batanghari', -1.7500, 103.8000, 'Jambi'),
    City('Bungo', -1.5833, 101.9167, 'Jambi'),
    City('Kerinci', -2.0833, 101.5000, 'Jambi'),
    City('Merangin', -2.1667, 101.7000, 'Jambi'),
    City('Muaro Jambi', -1.4833, 103.7500, 'Jambi'),
    City('Sarolangun', -2.2833, 102.6167, 'Jambi'),
    City('Tanjung Jabung Barat', -1.0833, 103.1667, 'Jambi'),
    City('Tanjung Jabung Timur', -1.0500, 103.6667, 'Jambi'),
    City('Tebo', -1.4167, 102.4167, 'Jambi'),
    
    // Bengkulu (9 Kabupaten + 1 Kota)
    // Kota (1)
    City('Bengkulu', -3.8004, 102.2655, 'Bengkulu'),
    
    // Kabupaten (9)
    City('Bengkulu Selatan', -4.3833, 103.1000, 'Bengkulu'),
    City('Bengkulu Tengah', -3.5000, 102.2500, 'Bengkulu'),
    City('Bengkulu Utara', -2.6167, 101.9833, 'Bengkulu'),
    City('Kaur', -4.6167, 103.4167, 'Bengkulu'),
    City('Kepahiang', -3.6167, 102.5833, 'Bengkulu'),
    City('Lebong', -3.1833, 102.1833, 'Bengkulu'),
    City('Mukomuko', -2.5833, 101.0833, 'Bengkulu'),
    City('Rejang Lebong', -3.4500, 102.5167, 'Bengkulu'),
    City('Seluma', -4.0833, 102.5167, 'Bengkulu'),
    
    // Sumatera Selatan (13 Kabupaten + 4 Kota)
    // Kota (4)
    City('Palembang', -2.9167, 104.7458, 'Sumatera Selatan'),
    City('Pagar Alam', -4.0400, 103.2300, 'Sumatera Selatan'),
    City('Lubuk Linggau', -3.3047, 102.8586, 'Sumatera Selatan'),
    City('Prabumulih', -3.4333, 104.2333, 'Sumatera Selatan'),
    
    // Kabupaten (13)
    City('Banyuasin', -2.1833, 104.7500, 'Sumatera Selatan'),
    City('Empat Lawang', -3.8000, 103.4167, 'Sumatera Selatan'),
    City('Lahat', -3.7833, 103.5500, 'Sumatera Selatan'),
    City('Muara Enim', -3.6167, 103.9167, 'Sumatera Selatan'),
    City('Musi Banyuasin', -2.5000, 104.3000, 'Sumatera Selatan'),
    City('Musi Rawas', -2.9167, 103.0833, 'Sumatera Selatan'),
    City('Musi Rawas Utara', -2.4333, 102.6167, 'Sumatera Selatan'),
    City('Ogan Ilir', -3.4500, 104.5833, 'Sumatera Selatan'),
    City('Ogan Komering Ilir', -3.2667, 105.2500, 'Sumatera Selatan'),
    City('Ogan Komering Ulu', -4.5167, 103.9833, 'Sumatera Selatan'),
    City('Ogan Komering Ulu Selatan', -4.8500, 103.7167, 'Sumatera Selatan'),
    City('Ogan Komering Ulu Timur', -4.1833, 104.3833, 'Sumatera Selatan'),
    City('Penukal Abab Lematang Ilir', -3.3500, 104.0833, 'Sumatera Selatan'),
    
    // Lampung (13 Kabupaten + 2 Kota)
    // Kota (2)
    City('Bandar Lampung', -5.4292, 105.2610, 'Lampung'),
    City('Metro', -5.1131, 105.3067, 'Lampung'),
    
    // Kabupaten (13)
    City('Lampung Barat', -5.0833, 104.2833, 'Lampung'),
    City('Lampung Selatan', -5.6333, 105.4833, 'Lampung'),
    City('Lampung Tengah', -4.8167, 105.2833, 'Lampung'),
    City('Lampung Timur', -4.8500, 105.6500, 'Lampung'),
    City('Lampung Utara', -4.8167, 104.6833, 'Lampung'),
    City('Mesuji', -3.4167, 105.4167, 'Lampung'),
    City('Pesawaran', -5.4167, 105.0833, 'Lampung'),
    City('Pesisir Barat', -5.6500, 103.9833, 'Lampung'),
    City('Pringsewu', -5.3583, 104.9750, 'Lampung'),
    City('Tanggamus', -5.4667, 104.6333, 'Lampung'),
    City('Tulang Bawang', -4.0833, 105.6167, 'Lampung'),
    City('Tulang Bawang Barat', -4.0167, 105.1833, 'Lampung'),
    City('Way Kanan', -4.2333, 104.5833, 'Lampung'),
    
    // Kepulauan Bangka Belitung (6 Kabupaten + 1 Kota)
    // Kota (1)
    City('Pangkal Pinang', -2.1176, 106.1136, 'Kepulauan Bangka Belitung'),
    
    // Kabupaten (6)
    City('Bangka', -1.8667, 106.1000, 'Kepulauan Bangka Belitung'),
    City('Bangka Barat', -1.8500, 105.1667, 'Kepulauan Bangka Belitung'),
    City('Bangka Selatan', -2.8333, 106.7500, 'Kepulauan Bangka Belitung'),
    City('Bangka Tengah', -2.6167, 106.1500, 'Kepulauan Bangka Belitung'),
    City('Belitung', -2.7667, 107.6333, 'Kepulauan Bangka Belitung'),
    City('Belitung Timur', -2.8500, 108.2167, 'Kepulauan Bangka Belitung'),
  ];

  /// Cari kota/kabupaten terdekat dari koordinat
  static String findNearestCity(double latitude, double longitude, String provinceName) {
    // Normalize province name untuk matching dengan city data
    final normalizedProvinceName = _normalizeProvinceName(provinceName);
    
    // Filter cities in the same province first
    var provinceCities = _cities.where((city) => city.province == normalizedProvinceName).toList();
    
    // If no cities in province, use all cities
    if (provinceCities.isEmpty) {
      provinceCities = _cities;
    }
    
    City? nearestCity;
    double minDistance = double.infinity;
    
    for (final city in provinceCities) {
      final distance = _calculateDistance(
        latitude, longitude,
        city.latitude, city.longitude,
      );
      
      if (distance < minDistance) {
        minDistance = distance;
        nearestCity = city;
      }
    }
    
    return nearestCity?.name ?? 'Wilayah $provinceName';
  }

  /// Dapatkan data City berdasarkan nama dan provinsi
  static City? getCityByName(String cityName, String provinceName) {
    // Normalize province name untuk matching dengan city data
    final normalizedProvinceName = _normalizeProvinceName(provinceName);
    
    try {
      // Cari di provinsi yang sama dulu
      final city = _cities.firstWhere(
        (city) => city.name == cityName && city.province == normalizedProvinceName,
      );
      return city;
    } catch (e) {
      // Jika tidak ditemukan dengan exact match, coba cari dengan nama saja
      try {
        final city = _cities.firstWhere(
          (city) => city.name == cityName,
        );
        return city;
      } catch (e) {
        return null;
      }
    }
  }

  // Province name mapping untuk normalisasi nama provinsi
  static const Map<String, String> _provinceNameMapping = {
    'Kep. Riau': 'Kepulauan Riau',
    'Kepulauan Riau': 'Kepulauan Riau',
    'Bangka Belitung': 'Kepulauan Bangka Belitung',
    'Kepulauan Bangka Belitung': 'Kepulauan Bangka Belitung',
  };

  /// Normalize province name untuk matching dengan city data
  static String _normalizeProvinceName(String provinceName) {
    return _provinceNameMapping[provinceName] ?? provinceName;
  }

  /// Cari beberapa kota/kabupaten terdekat dari koordinat dalam radius tertentu
  /// Returns list of city names sorted by distance
  static List<String> findNearestCities({
    required double latitude,
    required double longitude,
    required String provinceName,
    double radiusKm = 150.0, // Default radius 150km
    int maxCities = 10, // Max number of cities to return
    List<String> excludeCities = const [], // Cities to exclude from results
  }) {
    // Normalize province name untuk matching dengan city data
    final normalizedProvinceName = _normalizeProvinceName(provinceName);
    
    // Filter cities in the same province first
    var provinceCities = _cities.where((city) => city.province == normalizedProvinceName).toList();
    
    // If no cities in province, use all cities
    if (provinceCities.isEmpty) {
      provinceCities = _cities;
    }
    
    // Calculate distance for each city and filter by radius
    final citiesWithDistance = <Map<String, dynamic>>[];
    
    for (final city in provinceCities) {
      // Skip excluded cities
      if (excludeCities.contains(city.name)) {
        continue;
      }
      
      final distance = _calculateDistance(
        latitude, longitude,
        city.latitude, city.longitude,
      );
      
      if (distance <= radiusKm) {
        citiesWithDistance.add({
          'name': city.name,
          'distance': distance,
        });
      }
    }
    
    // Sort by distance
    citiesWithDistance.sort((a, b) => 
      (a['distance'] as double).compareTo(b['distance'] as double)
    );
    
    // Return top N cities
    var result = citiesWithDistance
        .take(maxCities)
        .map((city) => city['name'] as String)
        .toList();
    
    // If no cities found in radius (due to exclusions), try with larger radius or reset exclusions
    if (result.isEmpty) {
      if (excludeCities.isNotEmpty) {
        print('[CityLocator] No cities found after exclusions, trying without exclusions');
        // Try again without exclusions
        return findNearestCities(
          latitude: latitude,
          longitude: longitude,
          provinceName: provinceName,
          radiusKm: radiusKm,
          maxCities: maxCities,
          excludeCities: [], // No exclusions
        );
      } else {
        final nearestCity = findNearestCity(latitude, longitude, provinceName);
        result = [nearestCity];
      }
    }
    
    if (excludeCities.isNotEmpty) {
      print('[CityLocator] Excluded ${excludeCities.length} recent cities, found ${result.length} new cities');
    }
    
    return result;
  }

  /// Hitung jarak antara dua koordinat (Haversine formula)
  static double _calculateDistance(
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

/// Model untuk kota/kabupaten
class City {
  final String name;
  final double latitude;
  final double longitude;
  final String province;

  City(this.name, this.latitude, this.longitude, this.province);
}
