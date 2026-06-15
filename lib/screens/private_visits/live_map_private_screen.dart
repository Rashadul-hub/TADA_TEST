import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/location_data.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_button.dart';

class LiveMapPrivateScreen extends ConsumerStatefulWidget {
  final List<LocationData>? locationPoints;
  final double? totalGpsDistance;
  final double? startOdometer;
  final double? currentOdometer;

  const LiveMapPrivateScreen({
    Key? key,
    this.locationPoints,
    this.totalGpsDistance,
    this.startOdometer,
    this.currentOdometer, required totalDistance,
  }) : super(key: key);

  @override
  ConsumerState<LiveMapPrivateScreen> createState() =>
      _LiveMapPrivateScreenState();
}

class _LiveMapPrivateScreenState extends ConsumerState<LiveMapPrivateScreen> {
  bool _autoCenter = true;
  bool _showLocationList = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;

    // Watch route tracker for live updates
    final routeState = ref.watch(visitRouteTrackerProvider);
    final points = widget.locationPoints ?? routeState.points;
    final totalGpsDistance = widget.totalGpsDistance ?? routeState.totalKm;
    final startOdometer = widget.startOdometer ?? 0.0;
    final currentOdometer = widget.currentOdometer ?? startOdometer;

    // Calculate odometer distance
    final odometerDistance = currentOdometer - startOdometer;

    // Calculate variance
    final variance = odometerDistance > 0
        ? ((odometerDistance - totalGpsDistance).abs() / odometerDistance) * 100
        : 0.0;

    // Calculate current speed from last point
    double currentSpeed = 0;
    if (points.isNotEmpty) {
      currentSpeed = points.last.speed;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Map - Private Mode'),
        elevation: 0,
        backgroundColor: AppUtils.background,
        leading: AppUtils.buildBackButton(context),
        actions: [
          IconButton(
            icon: Icon(
              _autoCenter ? Icons.my_location : Icons.location_disabled,
              color: _autoCenter ? AppUtils.primary : AppUtils.textSecondary,
            ),
            onPressed: () => setState(() => _autoCenter = !_autoCenter),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map Container (Placeholder)
          Container(
            color: AppUtils.bgLight,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.map,
                    size: 64,
                    color: AppUtils.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Live Map View',
                    style: AppUtils.titleMedium(color: AppUtils.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Red polyline shows your route',
                    style: AppUtils.bodySmall(color: AppUtils.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  if (points.isNotEmpty)
                    Text(
                      '${points.length} location points tracked',
                      style: AppUtils.labelSmall(color: AppUtils.error),
                    ),
                ],
              ),
            ),
          ),

          // Bottom Info Panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppUtils.background,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppUtils.textPrimary.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag Handle
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppUtils.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Odometer Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Starting Odometer',
                              style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${startOdometer.toStringAsFixed(1)} km',
                              style: AppUtils.titleMedium().copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Current Odometer',
                              style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${currentOdometer.toStringAsFixed(1)} km',
                              style: AppUtils.titleMedium(color: AppUtils.error).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Distance Comparison
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppUtils.error.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppUtils.error.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GPS Distance',
                                    style: AppUtils.labelSmall(color: AppUtils.error),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${totalGpsDistance.toStringAsFixed(2)} km',
                                    style: AppUtils.labelLarge(color: AppUtils.error).copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Odometer Distance',
                                    style: AppUtils.labelSmall(color: AppUtils.error),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${odometerDistance.toStringAsFixed(2)} km',
                                    style: AppUtils.labelLarge(color: AppUtils.error).copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(
                              color: variance > 10 ? AppUtils.warning.withOpacity(0.1) : AppUtils.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Variance: ${variance.toStringAsFixed(2)}%',
                              style: AppUtils.labelSmall(
                                color: variance > 10 ? AppUtils.warning : AppUtils.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Live Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppUtils.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: AppUtils.error,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Live',
                            style: AppUtils.labelSmall(color: AppUtils.error).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // GPS Accuracy
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.bgLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppUtils.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.gps_fixed,
                            color: AppUtils.primary,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'GPS Accuracy: ±${(points.isNotEmpty ? points.last.accuracy : 5).toStringAsFixed(1)}m',
                            style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Toggle Location List
                    if (points.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _showLocationList = !_showLocationList),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppUtils.purpleBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF7C3AED)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _showLocationList ? Icons.expand_less : Icons.expand_more,
                                color: const Color(0xFF7C3AED),
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _showLocationList ? 'Hide Locations' : 'Show Locations',
                                style: AppUtils.labelSmall(color: const Color(0xFF7C3AED)),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Location List
                    if (_showLocationList && points.isNotEmpty)
                      Column(
                        children: [
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 150,
                            child: ListView.builder(
                              itemCount: points.length,
                              itemBuilder: (context, index) {
                                final point = points[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${index + 1}. ${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
                                        style: AppUtils.bodySmall(color: AppUtils.textPrimary),
                                      ),
                                      Text(
                                        DateFormat('HH:mm:ss').format(point.timestamp),
                                        style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Current Location Indicator
          Positioned(
            bottom: 250,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: AppUtils.error,
              onPressed: () {},
              child: const Icon(
                Icons.my_location,
                color: AppUtils.background,
              ),
            ),
          ),

          // Action Buttons
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Back',
                    onPressed: () => AppUtils.safeBack(context, fallbackRoute: '/dashboard'),
                    backgroundColor: AppUtils.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'End Visit',
                    onPressed: () => context.go('/visit-summary'),
                    backgroundColor: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
