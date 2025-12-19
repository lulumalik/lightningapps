import 'package:flutter/material.dart';

/// Danger level enumeration
enum DangerLevel {
  rendah,
  sedang,
  tinggi;

  String get displayName {
    switch (this) {
      case DangerLevel.rendah:
        return 'Rendah';
      case DangerLevel.sedang:
        return 'Sedang';
      case DangerLevel.tinggi:
        return 'Tinggi';
    }
  }

  Color get color {
    switch (this) {
      case DangerLevel.rendah:
        return const Color(0xFF4CAF50); // Green
      case DangerLevel.sedang:
        return const Color(0xFFFF9800); // Orange
      case DangerLevel.tinggi:
        return const Color(0xFFF44336); // Red
    }
  }

  Color get backgroundColor {
    switch (this) {
      case DangerLevel.rendah:
        return const Color(0xFFE8F5E9);
      case DangerLevel.sedang:
        return const Color(0xFFFFF3E0);
      case DangerLevel.tinggi:
        return const Color(0xFFFFEBEE);
    }
  }

  IconData get icon {
    switch (this) {
      case DangerLevel.rendah:
        return Icons.check_circle;
      case DangerLevel.sedang:
        return Icons.warning;
      case DangerLevel.tinggi:
        return Icons.dangerous;
    }
  }

  static DangerLevel fromAmplitude(double amplitude) {
    final amp = amplitude.abs();
    if (amp <= 32.8) {
      return DangerLevel.rendah;
    } else if (amp <= 59.0) {
      return DangerLevel.sedang;
    } else {
      return DangerLevel.tinggi;
    }
  }

  static DangerLevel fromIndex(int index) {
    switch (index) {
      case 0:
        return DangerLevel.rendah;
      case 1:
        return DangerLevel.sedang;
      case 2:
        return DangerLevel.tinggi;
      default:
        return DangerLevel.rendah;
    }
  }
}

/// Prediction result for a single day
class DayPrediction {
  final DateTime date;
  final String provinceName;
  final double amplitude;
  final double? latitude;
  final double? longitude;
  final List<String> affectedLocations; // Multiple affected cities/districts
  final DangerLevel dangerLevel;
  final int strikeCount;

  const DayPrediction({
    required this.date,
    required this.provinceName,
    required this.amplitude,
    this.latitude,
    this.longitude,
    required this.affectedLocations,
    required this.dangerLevel,
    required this.strikeCount,
  });

  String get formattedDate {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String get dayLabel {
    return 'H';
  }

  /// Get truncated location description for display (max 2 locations)
  String get locationDescription {
    if (affectedLocations.isEmpty) {
      return 'Wilayah $provinceName';
    }
    if (affectedLocations.length == 1) {
      return affectedLocations[0];
    }
    if (affectedLocations.length == 2) {
      return '${affectedLocations[0]}, ${affectedLocations[1]}';
    }
    // Show first 2 and indicate there are more
    return '${affectedLocations[0]}, ${affectedLocations[1]}, +${affectedLocations.length - 2} lainnya';
  }

  /// Get count of affected locations
  int get affectedLocationCount => affectedLocations.length;
}

/// Complete prediction result containing H, H+1, H+2
class PredictionResult {
  final String provinceName;
  final DateTime baseDate;
  final DayPrediction dayH;
  final DayPrediction dayH1;
  final DayPrediction dayH2;

  const PredictionResult({
    required this.provinceName,
    required this.baseDate,
    required this.dayH,
    required this.dayH1,
    required this.dayH2,
  });

  List<DayPrediction> get allDays => [dayH, dayH1, dayH2];

  DangerLevel get overallDangerLevel {
    // Return the highest danger level among all days
    if (dayH.dangerLevel == DangerLevel.tinggi ||
        dayH1.dangerLevel == DangerLevel.tinggi ||
        dayH2.dangerLevel == DangerLevel.tinggi) {
      return DangerLevel.tinggi;
    }
    if (dayH.dangerLevel == DangerLevel.sedang ||
        dayH1.dangerLevel == DangerLevel.sedang ||
        dayH2.dangerLevel == DangerLevel.sedang) {
      return DangerLevel.sedang;
    }
    return DangerLevel.rendah;
  }
}
