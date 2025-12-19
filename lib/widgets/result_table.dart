import 'package:flutter/material.dart';
import '../models/prediction_result.dart';
import 'affected_locations_modal.dart';

class ResultTable extends StatelessWidget {
  final PredictionResult result;

  const ResultTable({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.table_chart,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Tabel Prediksi Tingkat Bahaya Petir',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Provinsi: ${result.provinceName}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Table Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Table(
              border: TableBorder.all(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              columnWidths: const {
                0: FixedColumnWidth(50),
                1: FlexColumnWidth(1.5),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(2),
                4: FlexColumnWidth(1.2),
              },
              children: [
                // Header Row
                TableRow(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  children: [
                    _buildHeaderCell('No'),
                    _buildHeaderCell('Tanggal'),
                    _buildHeaderCell('Provinsi'),
                    _buildHeaderCell('Lokasi Perkiraan\n(Kota/Kabupaten)'),
                    _buildHeaderCell('Tingkat\nBahaya'),
                  ],
                ),
                // Data Rows
                _buildDataRow(context, 1, result.dayH, 'H'),
                _buildDataRow(context, 2, result.dayH1, 'H+1'),
                _buildDataRow(context, 3, result.dayH2, 'H+2'),
              ],
            ),
          ),
          
          // Footer note
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Catatan: Lokasi perkiraan menunjukkan kota/kabupaten yang berpotensi terdampak petir berdasarkan model AI. '
                      'H = Hari ini, H+1 = Besok, H+2 = Lusa.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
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

  Widget _buildHeaderCell(String text) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  TableRow _buildDataRow(BuildContext context, int no, DayPrediction day, String dayLabel) {
    final isEven = no % 2 == 0;
    
    return TableRow(
      decoration: BoxDecoration(
        color: isEven ? Colors.grey.shade50 : Colors.white,
      ),
      children: [
        _buildDataCell(no.toString(), alignment: TextAlign.center),
        _buildDataCell('$dayLabel\n${day.formattedDate}'),
        _buildDataCell(day.provinceName, alignment: TextAlign.center),
        _buildLocationCell(context, day),
        _buildDangerLevelCell(day.dangerLevel),
      ],
    );
  }

  Widget _buildLocationCell(BuildContext context, DayPrediction day) {
    final hasMultipleLocations = day.affectedLocationCount > 2;
    
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: InkWell(
        onTap: hasMultipleLocations
            ? () => AffectedLocationsModal.show(context, day)
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  day.locationDescription,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade800,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
              if (hasMultipleLocations) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: Colors.blue.shade600,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataCell(
    String text, {
    TextAlign alignment = TextAlign.left,
    Color? textColor,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Text(
          text,
          textAlign: alignment,
          style: TextStyle(
            fontSize: 12,
            color: textColor ?? Colors.grey.shade800,
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }

  Widget _buildDangerLevelCell(DangerLevel level) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: level.backgroundColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: level.color.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                level.icon,
                size: 14,
                color: level.color,
              ),
              const SizedBox(width: 6),
              Text(
                level.displayName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: level.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
