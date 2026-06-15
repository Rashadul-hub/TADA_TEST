import 'package:flutter/material.dart';
import '../config/typography.dart';

/// Shared stats card widget for displaying Distance, Speed, and Points metrics
/// 
/// This widget provides a consistent stats display across all visit screens
/// with optional current address display.
/// 
/// Example usage:
/// ```dart
/// VisitStatsCard(
///   distance: route.totalKm,
///   speed: locationTracking.averageSpeed,
///   pointCount: route.points.length,
///   currentAddress: locationTracking.currentAddress,
/// )
/// ```
class VisitStatsCard extends StatelessWidget {
  final double distance;
  final double speed;
  final int pointCount;
  final String? currentAddress;

  const VisitStatsCard({
    Key? key,
    required this.distance,
    required this.speed,
    required this.pointCount,
    this.currentAddress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(context, 'Distance', '${distance.toStringAsFixed(2)} km'),
                _buildStatColumn(context, 'Speed', '${speed.toStringAsFixed(1)} km/h'),
                _buildStatColumn(context, 'Points', pointCount.toString()),
              ],
            ),
            // Optional current address display
            if (currentAddress != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
                    const Divider(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            currentAddress!,
                            style: AppTypography.caption(context, color: Colors.grey),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.labelMedium(context, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.bodyLarge(context, weight: FontWeight.bold),
        ),
      ],
    );
  }
}
