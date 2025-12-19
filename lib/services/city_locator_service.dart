import 'dart:math' as math;

/// Service untuk mapping koordinat ke nama kota/kabupaten
class CityLocatorService {
  // Data kota/kabupaten di Sumatra dengan koordinat pusat
  static final List<City> _cities = [
    // Aceh
    City('Banda Aceh', 5.5483, 95.3238, 'Aceh'),
    City('Lhokseumawe', 5.1801, 97.1507, 'Aceh'),
    City('Sabang', 5.8947, 95.3197, 'Aceh'),
    City('Langsa', 4.4683, 97.9683, 'Aceh'),
    City('Aceh Besar', 5.4000, 95.5000, 'Aceh'),
    City('Aceh Selatan', 3.2000, 97.5000, 'Aceh'),
    City('Aceh Utara', 5.0000, 97.0000, 'Aceh'),
    
    // Sumatera Utara
    City('Medan', 3.5952, 98.6722, 'Sumatera Utara'),
    City('Binjai', 3.6000, 98.4854, 'Sumatera Utara'),
    City('Tebing Tinggi', 3.3281, 99.1628, 'Sumatera Utara'),
    City('Pematang Siantar', 2.9633, 99.0681, 'Sumatera Utara'),
    City('Tanjung Balai', 2.9675, 99.7953, 'Sumatera Utara'),
    City('Sibolga', 1.7425, 98.7792, 'Sumatera Utara'),
    City('Padang Sidempuan', 1.3789, 99.2719, 'Sumatera Utara'),
    City('Gunung Sitoli', 1.2864, 97.6147, 'Sumatera Utara'),
    City('Deli Serdang', 3.5000, 98.8000, 'Sumatera Utara'),
    City('Serdang Bedagai', 3.3500, 99.2000, 'Sumatera Utara'),
    City('Karo', 3.1500, 98.5000, 'Sumatera Utara'),
    City('Langkat', 3.8000, 98.3000, 'Sumatera Utara'),
    City('Asahan', 2.8000, 99.5000, 'Sumatera Utara'),
    City('Labuhanbatu', 2.0000, 100.0000, 'Sumatera Utara'),
    City('Tapanuli Utara', 2.0000, 98.8000, 'Sumatera Utara'),
    City('Tapanuli Selatan', 1.5000, 99.2000, 'Sumatera Utara'),
    City('Tapanuli Tengah', 1.8500, 98.5000, 'Sumatera Utara'),
    City('Toba', 2.4500, 99.0000, 'Sumatera Utara'),
    City('Nias', 1.0500, 97.5000, 'Sumatera Utara'),
    
    // Sumatera Barat
    City('Padang', -0.9471, 100.4172, 'Sumatera Barat'),
    City('Bukittinggi', -0.3055, 100.3692, 'Sumatera Barat'),
    City('Padang Panjang', -0.4614, 100.4044, 'Sumatera Barat'),
    City('Payakumbuh', -0.2197, 100.6333, 'Sumatera Barat'),
    City('Solok', -0.7917, 100.6558, 'Sumatera Barat'),
    City('Sawahlunto', -0.6819, 100.7800, 'Sumatera Barat'),
    City('Pariaman', -0.6189, 100.1200, 'Sumatera Barat'),
    City('Agam', -0.2500, 100.1500, 'Sumatera Barat'),
    City('Pasaman', 0.3500, 99.9500, 'Sumatera Barat'),
    City('Pesisir Selatan', -1.5000, 100.8000, 'Sumatera Barat'),
    City('Dharmasraya', -1.1000, 101.5000, 'Sumatera Barat'),
    City('Sijunjung', -0.6800, 101.0000, 'Sumatera Barat'),
    City('Tanah Datar', -0.4500, 100.5000, 'Sumatera Barat'),
    City('Padang Pariaman', -0.5500, 100.2000, 'Sumatera Barat'),
    City('Limapuluh Kota', 0.1000, 100.5000, 'Sumatera Barat'),
    City('Mentawai', -2.0500, 99.6500, 'Sumatera Barat'),
    
    // Riau
    City('Pekanbaru', 0.5333, 101.4500, 'Riau'),
    City('Dumai', 1.6667, 101.4500, 'Riau'),
    City('Bengkalis', 1.4667, 102.1000, 'Riau'),
    City('Siak', 0.8000, 101.9500, 'Riau'),
    City('Kampar', 0.3500, 101.1500, 'Riau'),
    City('Rokan Hulu', 0.8500, 100.4500, 'Riau'),
    City('Rokan Hilir', 2.0000, 100.8500, 'Riau'),
    City('Pelalawan', 0.2500, 102.0000, 'Riau'),
    City('Indragiri Hulu', -0.5000, 102.5000, 'Riau'),
    City('Indragiri Hilir', -0.3500, 103.2500, 'Riau'),
    City('Kuantan Singingi', -0.4500, 101.4500, 'Riau'),
    City('Meranti', 0.8500, 102.8000, 'Riau'),
    
    // Kepulauan Riau
    City('Batam', 1.0456, 104.0305, 'Kepulauan Riau'),
    City('Tanjung Pinang', 0.9167, 104.4500, 'Kepulauan Riau'),
    City('Bintan', 1.0000, 104.6000, 'Kepulauan Riau'),
    City('Karimun', 1.0000, 103.5000, 'Kepulauan Riau'),
    City('Natuna', 3.9700, 108.2500, 'Kepulauan Riau'),
    City('Lingga', -0.2000, 104.6000, 'Kepulauan Riau'),
    City('Anambas', 3.0000, 106.0000, 'Kepulauan Riau'),
    
    // Jambi
    City('Jambi', -1.6101, 103.6131, 'Jambi'),
    City('Sungai Penuh', -2.0632, 101.3931, 'Jambi'),
    City('Batang Hari', -1.7500, 103.8000, 'Jambi'),
    City('Bungo', -1.5000, 102.0000, 'Jambi'),
    City('Tebo', -1.4000, 102.5000, 'Jambi'),
    City('Muaro Jambi', -1.5000, 103.8500, 'Jambi'),
    City('Merangin', -2.0500, 101.8500, 'Jambi'),
    City('Sarolangun', -2.2500, 102.6500, 'Jambi'),
    City('Kerinci', -2.0000, 101.5000, 'Jambi'),
    City('Tanjung Jabung Barat', -1.1000, 103.3000, 'Jambi'),
    City('Tanjung Jabung Timur', -1.0500, 103.8500, 'Jambi'),
    
    // Bengkulu
    City('Bengkulu', -3.8004, 102.2655, 'Bengkulu'),
    City('Bengkulu Selatan', -4.3000, 103.0000, 'Bengkulu'),
    City('Bengkulu Utara', -3.3000, 102.0000, 'Bengkulu'),
    City('Bengkulu Tengah', -3.5500, 102.5000, 'Bengkulu'),
    City('Rejang Lebong', -3.4500, 102.6500, 'Bengkulu'),
    City('Lebong', -3.2000, 102.3000, 'Bengkulu'),
    City('Kepahiang', -3.6000, 102.5800, 'Bengkulu'),
    City('Seluma', -4.0500, 102.6500, 'Bengkulu'),
    City('Kaur', -4.6500, 103.3500, 'Bengkulu'),
    City('Mukomuko', -2.5500, 101.5500, 'Bengkulu'),
    
    // Sumatera Selatan
    City('Palembang', -2.9761, 104.7754, 'Sumatera Selatan'),
    City('Prabumulih', -3.4333, 104.2333, 'Sumatera Selatan'),
    City('Pagar Alam', -4.0256, 103.2297, 'Sumatera Selatan'),
    City('Lubuklinggau', -3.2946, 102.8614, 'Sumatera Selatan'),
    City('Banyuasin', -2.7500, 104.9000, 'Sumatera Selatan'),
    City('Musi Banyuasin', -2.5500, 104.3500, 'Sumatera Selatan'),
    City('Musi Rawas', -2.9500, 103.0500, 'Sumatera Selatan'),
    City('Muara Enim', -3.7000, 103.9000, 'Sumatera Selatan'),
    City('Lahat', -3.7900, 103.5400, 'Sumatera Selatan'),
    City('Empat Lawang', -3.6500, 102.7500, 'Sumatera Selatan'),
    City('Ogan Komering Ulu', -4.3500, 104.1500, 'Sumatera Selatan'),
    City('Ogan Komering Ilir', -3.3000, 105.1500, 'Sumatera Selatan'),
    City('Ogan Ilir', -3.4500, 104.7000, 'Sumatera Selatan'),
    City('Penukal Abab Lematang Ilir', -3.3000, 103.7000, 'Sumatera Selatan'),
    
    // Lampung
    City('Bandar Lampung', -5.4292, 105.2625, 'Lampung'),
    City('Metro', -5.1130, 105.3067, 'Lampung'),
    City('Lampung Selatan', -5.6500, 105.5500, 'Lampung'),
    City('Lampung Tengah', -4.8500, 105.0000, 'Lampung'),
    City('Lampung Utara', -4.8000, 104.7000, 'Lampung'),
    City('Lampung Timur', -5.0500, 105.7000, 'Lampung'),
    City('Lampung Barat', -5.1000, 104.2500, 'Lampung'),
    City('Tanggamus', -5.4000, 104.5500, 'Lampung'),
    City('Pesawaran', -5.4500, 105.0500, 'Lampung'),
    City('Pringsewu', -5.3500, 104.9500, 'Lampung'),
    City('Mesuji', -3.9000, 105.5000, 'Lampung'),
    City('Tulang Bawang', -4.3500, 105.5000, 'Lampung'),
    City('Way Kanan', -4.2500, 104.5000, 'Lampung'),
    
    // Bangka Belitung
    City('Pangkal Pinang', -2.1316, 106.1169, 'Kepulauan Bangka Belitung'),
    City('Bangka', -2.0000, 106.0000, 'Kepulauan Bangka Belitung'),
    City('Bangka Barat', -1.8500, 105.6500, 'Kepulauan Bangka Belitung'),
    City('Bangka Tengah', -2.3000, 106.2500, 'Kepulauan Bangka Belitung'),
    City('Bangka Selatan', -2.8500, 106.7500, 'Kepulauan Bangka Belitung'),
    City('Belitung', -2.7700, 107.6400, 'Kepulauan Bangka Belitung'),
    City('Belitung Timur', -2.9500, 108.2000, 'Kepulauan Bangka Belitung'),
  ];

  /// Cari kota/kabupaten terdekat dari koordinat
  static String findNearestCity(double latitude, double longitude, String provinceName) {
    // Filter cities in the same province first
    var provinceCities = _cities.where((city) => city.province == provinceName).toList();
    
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

  /// Cari beberapa kota/kabupaten terdekat dari koordinat dalam radius tertentu
  /// Returns list of city names sorted by distance
  static List<String> findNearestCities({
    required double latitude,
    required double longitude,
    required String provinceName,
    double radiusKm = 150.0, // Default radius 150km
    int maxCities = 10, // Max number of cities to return
  }) {
    // Filter cities in the same province first
    var provinceCities = _cities.where((city) => city.province == provinceName).toList();
    
    // If no cities in province, use all cities
    if (provinceCities.isEmpty) {
      provinceCities = _cities;
    }
    
    // Calculate distance for each city and filter by radius
    final citiesWithDistance = <Map<String, dynamic>>[];
    
    for (final city in provinceCities) {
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
    final result = citiesWithDistance
        .take(maxCities)
        .map((city) => city['name'] as String)
        .toList();
    
    // If no cities found in radius, return at least the nearest one
    if (result.isEmpty) {
      final nearestCity = findNearestCity(latitude, longitude, provinceName);
      return [nearestCity];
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
