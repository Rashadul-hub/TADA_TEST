import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/location_data.dart';
import '../../models/visit_segment.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_button.dart';

class LiveMapMixedScreen extends ConsumerStatefulWidget {
  final List<VisitSegment>? segments;
  final List<LocationData>? locationPoints;
  final double? totalDistance;

  const LiveMapMixedScreen({
    Key? key,
    this.segments,
    this.locationPoints,
    this.totalDistance,
  }) : super(key: key);

  @override
  ConsumerState<LiveMapMixedScreen> createState() =>
      _LiveMapMixedScreenState();
}

class _LiveMapMixedScreenState extends ConsumerState<LiveMapMixedScreen> {
  bool _autoCenter = true;
  bool _showSegmentList = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Watch route tracker for live updates
    final routeState = ref.watch(visitRouteTrackerProvider);
    final points = widget.locationPoints ?? routeState.points;
    final totalDistance = widget.totalDistance ?? routeState.totalKm;
    final segments = widget.segments ?? [];

    // Calculate segment totals
    double publicDistance = 0;
    double privateDistance = 0;
    for (final segment in segments) {
      if (segment.segmentType.toString().contains('public')) {
        publicDistance += segment.gpsDistance ?? 0;
      } else {
        privateDistance += segment.gpsDistance ?? 0;
      }
    }

    // Calculate current speed from last point
    double currentSpeed = 0;
    if (points.isNotEmpty) {
      currentSpeed = points.last.speed;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Map - Mixed Mode'),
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
                    'Color-coded polyline shows mode segments',
                    style: AppUtils.bodySmall(color: AppUtils.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  if (points.isNotEmpty)
                    Text(
                      '${points.length} location points tracked',
                      style: AppUtils.labelSmall(color: AppUtils.primary),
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

                    // Total Distance and Speed
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Distance',
                              style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${totalDistance.toStringAsFixed(2)} km',
                              style: AppUtils.titleMedium(color: AppUtils.textPrimary).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Current Speed',
                              style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${currentSpeed.toStringAsFixed(1)} km/h',
                              style: AppUtils.titleMedium(color: AppUtils.textPrimary).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Segment Breakdown
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.bgLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppUtils.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Segment Breakdown',
                            style: AppUtils.labelSmall(color: AppUtils.textSecondary).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: AppUtils.info,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Public',
                                        style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                                      ),
                                      Text(
                                        '${publicDistance.toStringAsFixed(2)} km',
                                        style: AppUtils.labelLarge(color: AppUtils.info).copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: AppUtils.error,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Private',
                                        style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                                      ),
                                      Text(
                                        '${privateDistance.toStringAsFixed(2)} km',
                                        style: AppUtils.labelLarge(color: AppUtils.error).copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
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
                        color: AppUtils.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: AppUtils.primary,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Live',
                            style: AppUtils.labelSmall(color: AppUtils.primary).copyWith(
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

                    // Toggle Segment List
                    if (segments.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _showSegmentList = !_showSegmentList),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppUtils.orangeBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppUtils.warning),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _showSegmentList ? Icons.expand_less : Icons.expand_more,
                                color: AppUtils.warning,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _showSegmentList ? 'Hide Segments' : 'Show Segments',
                                style: AppUtils.labelSmall(color: AppUtils.warning),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Segment List
                    if (_showSegmentList && segments.isNotEmpty)
                      Column(
                        children: [
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 150,
                            child: ListView.builder(
                              itemCount: segments.length,
                              itemBuilder: (context, index) {
                                final segment = segments[index];
                                final isPublic = segment.segmentType.toString().contains('public');
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: isPublic ? AppUtils.info : AppUtils.error,
                                              borderRadius: BorderRadius.circular(1),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${index + 1}. ${isPublic ? 'Public' : 'Private'} - ${(segment.gpsDistance ?? 0).toStringAsFixed(2)} km',
                                            style: AppUtils.bodySmall(color: AppUtils.textPrimary),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        DateFormat('HH:mm:ss').format(segment.startTime),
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
              backgroundColor: AppUtils.primary,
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
