import 'package:flutter/material.dart';
import '../../../../config/theme.dart';
import '../../../../config/typography.dart';
import '../../../../models/location_data.dart';

/// Widget to display location information for attendance records
class LocationDisplay extends StatelessWidget {
  final LocationData? location;
  final String label;
  final VoidCallback? onTap;

  const LocationDisplay({
    Key? key,
    required this.location,
    required this.label,
    this.onTap,
  }) : super(key: key);

  String _formatLocation() {
    if (location == null) {
      return 'Location not available';
    }

    // Show coordinates
    return '${location!.latitude.toStringAsFixed(4)}, ${location!.longitude.toStringAsFixed(4)}';
  }

  @override
  Widget build(BuildContext context) {
    final locationText = _formatLocation();
    final isAvailable = location != null;

    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_on,
            size: 16,
            color: isAvailable ? AppTheme.primary : AppTheme.textSecondary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.caption(
                    context,
                    color: AppTheme.textSecondary,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  locationText,
                  style: AppTypography.bodySmall(
                    context,
                    color: isAvailable
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
