import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/prediction_result.dart';
import '../services/province_service.dart';
import '../services/kotkab_service.dart';

class ResultMap extends StatefulWidget {
  final PredictionResult result;

  const ResultMap({super.key, required this.result});

  @override
  State<ResultMap> createState() => _ResultMapState();
}

class _ResultMapState extends State<ResultMap> {
  Province? _province;
  List<Kotkab> _kotkabs = [];
  bool _isLoading = true;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _loadProvince();
  }

  @override
  void didUpdateWidget(ResultMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Check if province changed
    if (oldWidget.result.provinceName != widget.result.provinceName) {
      print('🗺️ Province changed from ${oldWidget.result.provinceName} to ${widget.result.provinceName}');
      _loadProvince(); // Reload province data and update map
    }
  }

  Future<void> _loadProvince() async {
    try {
      await ProvinceService.loadProvinces();
      final province = ProvinceService.findProvinceByName(widget.result.provinceName);
      
      // Load kotkabs for this province
      final kotkabs = await KotkabService.loadKotkabsForProvince(widget.result.provinceName);
      
      setState(() {
        _province = province;
        _kotkabs = kotkabs;
        _isLoading = false;
      });
      
      // Move map to new province center
      if (province != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(province.center, 7.0);
          print('🎯 Map moved to ${province.name}: ${province.center}');
        });
      }
    } catch (e) {
      print('Error loading province: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 400,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey[100],
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_province == null) {
      return Container(
        height: 400,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey[100],
        ),
        child: const Center(
          child: Text('Provinsi tidak ditemukan'),
        ),
      );
    }

    // Use province center for map center
    final center = _province!.center;
    
    return Container(
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 7.0,
              minZoom: 5.0,
              maxZoom: 12.0,
            ),
            children: [
              // OpenStreetMap Tile Layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.lightningapps',
                maxZoom: 19,
              ),
              
              // Province boundary polygon from GeoJSON (lighter)
              PolygonLayer(
                polygons: _buildProvincePolygon(),
              ),
              
              // Kotkab polygons untuk area kabupaten/kota yang terdeteksi
              PolygonLayer(
                polygons: _buildKotkabPolygons(),
              ),
            ],
          ),
          
          // Province name overlay
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.result.provinceName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  List<Polygon> _buildProvincePolygon() {
    if (_province == null || _province!.coordinates.isEmpty) {
      return [];
    }
    
    // Create polygons from GeoJSON coordinates (lighter untuk background)
    final polygons = <Polygon>[];
    
    for (final polygonCoords in _province!.coordinates) {
      if (polygonCoords.isEmpty) continue;
      
      polygons.add(
        Polygon(
          points: polygonCoords,
          color: Colors.grey.withOpacity(0.05), // Lebih transparan
          borderColor: widget.result.overallDangerLevel.color.withOpacity(0.6),
          borderStrokeWidth: 2.5,
          isFilled: true,
        ),
      );
    }
    
    return polygons;
  }

  /// Build kotkab polygons untuk area kabupaten/kota yang terdeteksi
  List<Polygon> _buildKotkabPolygons() {
    final polygons = <Polygon>[];
    
    // Gabungkan semua affected locations dari H, H+1, H+2
    final allLocations = <String>{};
    allLocations.addAll(widget.result.dayH.affectedLocations);
    allLocations.addAll(widget.result.dayH1.affectedLocations);
    allLocations.addAll(widget.result.dayH2.affectedLocations);
    
    // Buat polygon untuk setiap kabupaten/kota yang terdeteksi
    for (final cityName in allLocations) {
      final kotkab = KotkabService.findKotkabByName(cityName, widget.result.provinceName, _kotkabs);
      if (kotkab != null && kotkab.coordinates.isNotEmpty) {
        // Tentukan warna berdasarkan danger level tertinggi untuk kota ini
        final dangerLevel = _getDangerLevelForCity(cityName);
        
        // Create polygon for each coordinate set in the kotkab
        for (final polygonCoords in kotkab.coordinates) {
          if (polygonCoords.isNotEmpty) {
            polygons.add(
              Polygon(
                points: polygonCoords,
                color: dangerLevel.color.withOpacity(0.3),
                borderColor: dangerLevel.color.withOpacity(0.9),
                borderStrokeWidth: 2.5,
                isFilled: true,
              ),
            );
          }
        }
      }
    }
    
    return polygons;
  }

  /// Dapatkan danger level tertinggi untuk kota tertentu
  DangerLevel _getDangerLevelForCity(String cityName) {
    var highestLevel = DangerLevel.rendah;
    
    // Cek di H
    if (widget.result.dayH.affectedLocations.contains(cityName)) {
      if (widget.result.dayH.dangerLevel.index > highestLevel.index) {
        highestLevel = widget.result.dayH.dangerLevel;
      }
    }
    
    // Cek di H+1
    if (widget.result.dayH1.affectedLocations.contains(cityName)) {
      if (widget.result.dayH1.dangerLevel.index > highestLevel.index) {
        highestLevel = widget.result.dayH1.dangerLevel;
      }
    }
    
    // Cek di H+2
    if (widget.result.dayH2.affectedLocations.contains(cityName)) {
      if (widget.result.dayH2.dangerLevel.index > highestLevel.index) {
        highestLevel = widget.result.dayH2.dangerLevel;
      }
    }
    
    return highestLevel;
  }
}
