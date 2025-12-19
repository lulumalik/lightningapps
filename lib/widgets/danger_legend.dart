import 'package:flutter/material.dart';
import '../models/prediction_result.dart';

class DangerLegend extends StatelessWidget {
  const DangerLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.flash_on,
                  size: 14,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Tingkat Bahaya',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildCompactLegendItem(
                  DangerLevel.rendah,
                  'Rendah',
                  '0.3 - 32.8 kA',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactLegendItem(
                  DangerLevel.sedang,
                  'Sedang',
                  '32.9 - 59.0 kA',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactLegendItem(
                  DangerLevel.tinggi,
                  'Tinggi',
                  '59.1 - 741.9 kA',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLegendItem(DangerLevel level, String title, String range) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: level.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: level.color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            level.icon,
            size: 16,
            color: level.color,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: level.color,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              range,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
