import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prediction_provider.dart';

class PredictionButton extends StatelessWidget {
  const PredictionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PredictionProvider>(
      builder: (context, provider, _) {
        final canPredict = provider.canPredict && !provider.isLoading;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Main Predict Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: canPredict ? () => provider.predict() : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade500,
                  elevation: canPredict ? 4 : 0,
                  shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: provider.isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.flash_on, size: 24),
                          SizedBox(width: 12),
                          Text(
                            'PREDIKSI',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            
            // Helper text
            if (!provider.canPredict) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: Colors.orange.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Pilih provinsi terlebih dahulu',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade600,
                    ),
                  ),
                ],
              ),
            ],
            
            // Reset button if there's a result
            if (provider.predictionResult != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => provider.clearResult(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reset Hasil'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey.shade600,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
