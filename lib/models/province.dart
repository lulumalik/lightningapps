/// Province model representing a Sumatra province with its boundaries
class Province {
  final String name;
  final double minLat;
  final double maxLat;
  final double minLon;
  final double maxLon;
  final double centerLat;
  final double centerLon;
  final double avgAmplitude;

  const Province({
    required this.name,
    required this.minLat,
    required this.maxLat,
    required this.minLon,
    required this.maxLon,
    required this.centerLat,
    required this.centerLon,
    required this.avgAmplitude,
  });

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      name: json['name'] as String,
      minLat: (json['min_lat'] as num).toDouble(),
      maxLat: (json['max_lat'] as num).toDouble(),
      minLon: (json['min_lon'] as num).toDouble(),
      maxLon: (json['max_lon'] as num).toDouble(),
      centerLat: (json['center_lat'] as num).toDouble(),
      centerLon: (json['center_lon'] as num).toDouble(),
      avgAmplitude: (json['avg_amplitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'min_lat': minLat,
      'max_lat': maxLat,
      'min_lon': minLon,
      'max_lon': maxLon,
      'center_lat': centerLat,
      'center_lon': centerLon,
      'avg_amplitude': avgAmplitude,
    };
  }

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Province && runtimeType == other.runtimeType && name == other.name;

  @override
  int get hashCode => name.hashCode;
}
