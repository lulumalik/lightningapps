import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/prediction_result.dart';
import '../services/province_service.dart';

class ResultMap extends StatefulWidget {
  final PredictionResult result;

  const ResultMap({super.key, required this.result});

  @override
  State<ResultMap> createState() => _ResultMapState();
}

class _ResultMapState extends State<ResultMap> {
  Province? _province;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProvince();
  }

  Future<void> _loadProvince() async {
    try {
      await ProvinceService.loadProvinces();
      final province = ProvinceService.findProvinceByName(widget.result.provinceName);
      
      setState(() {
        _province = province;
        _isLoading = false;
      });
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
              
              // Province boundary polygon from GeoJSON
              PolygonLayer(
                polygons: _buildProvincePolygon(),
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
    
    // Create polygons from GeoJSON coordinates
    final polygons = <Polygon>[];
    
    for (final polygonCoords in _province!.coordinates) {
      if (polygonCoords.isEmpty) continue;
      
      polygons.add(
        Polygon(
          points: polygonCoords,
          color: widget.result.overallDangerLevel.color.withOpacity(0.1),
          borderColor: widget.result.overallDangerLevel.color.withOpacity(0.8),
          borderStrokeWidth: 2,
          isFilled: true,
        ),
      );
    }
    
    return polygons;
  }
}
