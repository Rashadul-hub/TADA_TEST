import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:tada_tracking_system/config/theme.dart';
import '../config/typography.dart';
import '../models/location_data.dart';
import '../models/mode_switch_marker.dart';
import '../providers/visit_route_tracker_provider.dart';
import 'package:intl/intl.dart';

/// Ramer-Douglas-Peucker algorithm for polyline simplification
// List<LatLng> _rdpSimplify(List<LatLng> points, {required double epsilon}) {
//   if (points.length < 3) return points;
//
//   double _perpendicularDistance(LatLng point, LatLng lineStart, LatLng lineEnd) {
//     final dx = lineEnd.longitude - lineStart.longitude;
//     final dy = lineEnd.latitude - lineStart.latitude;
//     final num = (dy * point.longitude - dx * point.latitude + lineEnd.longitude * lineStart.latitude - lineEnd.latitude * lineStart.longitude).abs();
//     final den = sqrt(dx * dx + dy * dy);
//     return den == 0 ? 0 : num / den;
//   }
//
//   double maxDist = 0;
//   int maxIndex = 0;
//
//   for (int i = 1; i < points.length - 1; i++) {
//     final dist = _perpendicularDistance(points[i], points.first, points.last);
//     if (dist > maxDist) {
//       maxDist = dist;
//       maxIndex = i;
//     }
//   }
//
//   if (maxDist > epsilon) {
//     final left = _rdpSimplify(points.sublist(0, maxIndex + 1), epsilon: epsilon);
//     final right = _rdpSimplify(points.sublist(maxIndex), epsilon: epsilon);
//     return [...left.sublist(0, left.length - 1), ...right];
//   } else {
//     return [points.first, points.last];
//   }
// }

class VisitMapWidget extends ConsumerWidget {
  final List<LocationData>? locationPoints;
  final String? title;
  final double height;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final bool isDestinationReached;
  final List<ModeSwitchMarker>? modeSwitchMarkers;

  const VisitMapWidget({
    Key? key,
    this.locationPoints,
    this.title,
    this.height = 300,
    this.destinationLatitude,
    this.destinationLongitude,
    this.isDestinationReached = false,
    this.modeSwitchMarkers,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // CRITICAL FIX: Watch provider for real-time updates
    final route = ref.watch(visitRouteTrackerProvider);
    final points = locationPoints ?? route.points;

    return _VisitMapWidgetContent(
      points: points,
      title: title,
      height: height,
      destinationLatitude: destinationLatitude,
      destinationLongitude: destinationLongitude,
      isDestinationReached: isDestinationReached,
      modeSwitchMarkers: modeSwitchMarkers,
    );
  }
}

class _VisitMapWidgetContent extends StatefulWidget {
  final List<LocationData> points;
  final String? title;
  final double height;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final bool isDestinationReached;
  final List<ModeSwitchMarker>? modeSwitchMarkers;

  const _VisitMapWidgetContent({
    Key? key,
    required this.points,
    this.title,
    required this.height,
    this.destinationLatitude,
    this.destinationLongitude,
    this.isDestinationReached = false,
    this.modeSwitchMarkers,
  }) : super(key: key);

  @override
  State<_VisitMapWidgetContent> createState() => _VisitMapWidgetContentState();
}

// class _VisitMapWidgetContentState extends State<_VisitMapWidgetContent> {
//   late MapController mapController;
//   double? _lastZoom;
//   DateTime? _lastRenderTime;
//   int _renderCount = 0;
//   Timer? _mapUpdateDebounceTimer;
//   static const Duration mapUpdateDebounce = Duration(milliseconds: 500);
//   int _pendingPointCount = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     mapController = MapController();
//     _lastRenderTime = DateTime.now();
//     print('🎬 [VisitMapWidget] Widget initialized at ${_lastRenderTime!.toIso8601String()}');
//   }
//
//   LatLngBounds _calculateBounds(List<LocationData> points) {
//     if (points.isEmpty) {
//       return LatLngBounds(
//         const LatLng(0, 0),
//         const LatLng(0, 0),
//       );
//     }
//
//     double minLat = points.first.latitude;
//     double maxLat = points.first.latitude;
//     double minLng = points.first.longitude;
//     double maxLng = points.first.longitude;
//
//     for (final point in points) {
//       minLat = minLat > point.latitude ? point.latitude : minLat;
//       maxLat = maxLat < point.latitude ? point.latitude : maxLat;
//       minLng = minLng > point.longitude ? point.longitude : minLng;
//       maxLng = maxLng < point.longitude ? point.longitude : maxLng;
//     }
//
//     return LatLngBounds(
//       LatLng(minLat, minLng),
//       LatLng(maxLat, maxLng),
//     );
//   }
//
//   // void _fitBounds() {
//   //   final points = widget.points;
//   //
//   //   if (points.isEmpty) return;
//   //
//   //   try {
//   //     final bounds = _calculateBounds(points);
//   //     mapController.fitBounds(
//   //       bounds,
//   //       options: const FitBoundsOptions(padding: EdgeInsets.all(100)),
//   //     );
//   //   } catch (e) {
//   //     print('⚠️  [VisitMapWidget] Error fitting bounds: $e');
//   //   }
//   // }
//   void _fitBounds() {
//     final points = widget.points;
//
//     if (points.isEmpty) return;
//
//     try {
//       final bounds = _calculateBounds(points);
//       mapController.fitCamera(
//         CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(100),)
//       );
//     } catch (e) {
//       print('⚠️  [VisitMapWidget] Error fitting bounds: $e');
//     }
//   }
//
//   List<Marker> _buildMarkers(List<LocationData> points) {
//     if (points.isEmpty) return [];
//
//     final markers = <Marker>[];
//
//     // Start marker (green)
//     markers.add(
//       Marker(
//         point: LatLng(
//           points.first.latitude,
//           points.first.longitude,
//         ),
//         rotate: true,
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.green,
//             shape: BoxShape.circle,
//             border: Border.all(color: Colors.white, width: 2),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.3),
//                 blurRadius: 4,
//               ),
//             ],
//           ),
//           child: const Icon(Icons.location_on, color: Colors.white, size: 20),
//         ),
//       ),
//     );
//
//     // End marker (blue) - Current location with direction arrow
//     final currentPoint = points.last;
//     final double safeHeading = (currentPoint.heading.isNaN ||
//         currentPoint.heading.isInfinite)
//         ? 0.0
//         : currentPoint.heading;
//     markers.add(
//       Marker(
//         point: LatLng(
//           currentPoint.latitude,
//           currentPoint.longitude,
//         ),
//         rotate: true,
//         child: Transform.rotate(
//           angle: safeHeading * (math.pi /180),
//           child: Transform.rotate(
//             angle: (currentPoint.heading * 3.14159 / 180),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: AppTheme.kaziRed,
//                 shape: BoxShape.circle,
//                 border: Border.all(color: Colors.white, width: 3),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.4),
//                     blurRadius: 6,
//                   ),
//                 ],
//               ),
//               child: const Icon(Icons.navigation, color: Colors.white, size: 24),
//             ),
//           ),
//         ),
//       ),
//     );
//
//     // Destination marker (blue when pending, green when reached)
//     if (widget.destinationLatitude != null && widget.destinationLongitude != null) {
//
//       // final destinationColor = widget.isDestinationReached ? Colors.green : Colors.blue;
//       final destinationColor = widget.isDestinationReached ? AppTheme.kaziGold : AppTheme.kaziPurple;
//       final destinationIcon = widget.isDestinationReached ? Icons.check_circle : Icons.location_on;
//
//       markers.add(
//         Marker(
//           point: LatLng(
//             widget.destinationLatitude!,
//             widget.destinationLongitude!,
//           ),
//           width: 40,
//           height: 40,
//           child: Container(
//             decoration: BoxDecoration(
//               color: destinationColor,
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 3),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.4),
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Icon(
//               destinationIcon,
//               color: Colors.white,
//               size: 24,
//             ),
//           ),
//         ),
//       );
//
//       print(' [VisitMapWidget] Destination marker added: (${widget.destinationLatitude}, ${widget.destinationLongitude}), reached: ${widget.isDestinationReached}');
//     }
//
//     // Mode switch markers
//     if (widget.modeSwitchMarkers != null && widget.modeSwitchMarkers!.isNotEmpty) {
//       markers.addAll(_buildModeSwitchMarkers());
//     }
//
//     // Intermediate markers (blue)
//     for (int i = 1; i < points.length - 1; i++) {
//       markers.add(
//         Marker(
//           point: LatLng(
//             points[i].latitude,
//             points[i].longitude,
//           ),
//           width: 10,
//           height: 10,
//           child: Container(
//             decoration: BoxDecoration(
//               color: AppTheme.kaziGold,
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 1),
//             ),
//             child: const Icon(Icons.circle, color: Colors.blue, size: 1),
//           ),
//         ),
//       );
//     }
//
//     return markers;
//   }
//
//   /// Build markers for mode switches
//   /// PRIVATE→PUBLIC switches display with blue icon
//   /// PUBLIC→PRIVATE switches display with red icon
//   List<Marker> _buildModeSwitchMarkers() {
//     if (widget.modeSwitchMarkers == null || widget.modeSwitchMarkers!.isEmpty) {
//       return [];
//     }
//
//     final markers = <Marker>[];
//
//     for (final switchMarker in widget.modeSwitchMarkers!) {
//       final markerIcon = _getMarkerIcon(switchMarker.switchType);
//       // final markerColor = switchMarker.switchType == 'PRIVATE_TO_PUBLIC'
//       //     ? Colors.blue
//       //     : Colors.red;
//       final markerColor = switchMarker.switchType == 'PRIVATE_TO_PUBLIC'
//           ? AppTheme.kaziPurple
//           : AppTheme.kaziRed;
//
//       markers.add(
//         Marker(
//           point: LatLng(
//             switchMarker.latitude,
//             switchMarker.longitude,
//           ),
//           width: 36,
//           height: 36,
//           child: GestureDetector(
//             onTap: () => _showMarkerInfo(switchMarker),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: markerColor,
//                 shape: BoxShape.circle,
//                 border: Border.all(color: Colors.white, width: 2.5),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.35),
//                     blurRadius: 6,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Icon(
//                 markerIcon,
//                 color: Colors.white,
//                 size: 20,
//               ),
//             ),
//           ),
//         ),
//       );
//     }
//
//     print('🗺️  [VisitMapWidget] Added ${markers.length} mode switch markers');
//     return markers;
//   }
//
//   /// Get the appropriate icon for a mode switch type
//   IconData _getMarkerIcon(String switchType) {
//     switch (switchType) {
//       case 'PRIVATE_TO_PUBLIC':
//         return Icons.swap_horiz; // Blue icon for switching to public
//       case 'PUBLIC_TO_PRIVATE':
//         return Icons.swap_horiz; // Red icon for switching to private
//       default:
//         return Icons.swap_horiz;
//     }
//   }
//
//   /// Show information dialog when a mode switch marker is tapped
//   void _showMarkerInfo(ModeSwitchMarker marker) {
//     final timeFormat = DateFormat('h:mm a');
//     final dateFormat = DateFormat('MMM d, yyyy');
//
//     final switchTypeDisplay = marker.switchType == 'PRIVATE_TO_PUBLIC'
//         ? 'Switched to PUBLIC Mode'
//         : 'Switched to PRIVATE Mode';
//
//     final markerColor = marker.switchType == 'PRIVATE_TO_PUBLIC'
//         ? Colors.blue
//         : Colors.red;
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//         ),
//         title: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: markerColor.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.swap_horiz,
//                 color: markerColor,
//                 size: 24,
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 'Mode Switch',
//                 style: AppTypography.titleMedium(context, weight: FontWeight.bold),
//               ),
//             ),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: markerColor.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     marker.switchType == 'PRIVATE_TO_PUBLIC'
//                         ? Icons.directions_bus
//                         : Icons.directions_car,
//                     color: markerColor,
//                     size: 20,
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       switchTypeDisplay,
//                       style: AppTypography.labelLarge(context, color: markerColor, weight: FontWeight.w600),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             _buildInfoRow(
//               Icons.access_time,
//               'Time',
//               timeFormat.format(marker.timestamp),
//             ),
//             const SizedBox(height: 8),
//             _buildInfoRow(
//               Icons.calendar_today,
//               'Date',
//               dateFormat.format(marker.timestamp),
//             ),
//             const SizedBox(height: 8),
//             _buildInfoRow(
//               Icons.location_on,
//               'Location',
//               '${marker.latitude.toStringAsFixed(6)}, ${marker.longitude.toStringAsFixed(6)}',
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: Text('Close',style: AppTypography.labelMedium(context,color: AppTheme.kaziBlack)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// Helper method to build info rows in the marker dialog
//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, size: 16, color: AppTheme.textSecondary),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 value,
//                 style: AppTypography.labelLarge(context, weight: FontWeight.w600,color: AppTheme.kaziBlack),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // List<LatLng> _getPolylinePoints(List<LocationData> points) {
//   //   // CRITICAL FIX: Use Ramer-Douglas-Peucker algorithm (O(n log n) instead of O(n²))
//   //   if (points.length <= 2) {
//   //     return points.map((p) => LatLng(p.latitude, p.longitude)).toList();
//   //   }
//   //
//   //   final simplified = _rdpSimplify(
//   //     points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
//   //     epsilon: 0.00005,  // ~5 meters at zoom 17
//   //   );
//   //
//   //   print('🗺️  [VisitMapWidget] Polyline optimized: ${points.length} → ${simplified.length} points (preserved ${((simplified.length / points.length) * 100).toStringAsFixed(1)}%)');
//   //   return simplified;
//   // }
//   ///
//   // List<LatLng> _getPolylinePoints(List<LocationData> points) {
//   //   if (points.length <= 1) return [];
//   //
//   //   final rawPoints = points.map((p) => LatLng(p.latitude, p.longitude)).toList();
//   //   final path = latlong.Path.from(rawPoints);
//   //
//   //   // '50.0' = target distance in meters between points; adjust as needed
//   //   final smoothedPath = path.equalize(50.0, smoothPath: true);
//   //   final smoothedPoints = smoothedPath.toList();
//   //   print('🗺️ [VisitMapWidget] Polyline smoothed: ${rawPoints.length} → ${smoothedPoints.length} points');
//   //
//   //   return smoothedPoints;
//   // }
//
//   @override
//   void didUpdateWidget(_VisitMapWidgetContent oldWidget) {
//     super.didUpdateWidget(oldWidget);
//
//     // CRITICAL FIX: Detect when points change by comparing length
//     final oldLength = oldWidget.points.length;
//     final newLength = widget.points.length;
//
//     if (oldLength != newLength && widget.points.isNotEmpty) {
//       _pendingPointCount = newLength - oldLength;
//
//       // DEBOUNCE: Cancel previous timer and start new one
//       _mapUpdateDebounceTimer?.cancel();
//       _mapUpdateDebounceTimer = Timer(mapUpdateDebounce, () {
//         if (mounted) {
//           _updateMapWithBatchedPoints();
//         }
//       });
//     }
//   }
//
//   void _updateMapWithBatchedPoints() {
//     if (!mounted || widget.points.isEmpty) return;
//
//     final now = DateTime.now();
//     final timeSinceLastRender = _lastRenderTime != null
//       ? now.difference(_lastRenderTime!).inMilliseconds
//       : 0;
//     _renderCount++;
//
//     print('🗺️  [VisitMapWidget] Batched update: +$_pendingPointCount points (Render #$_renderCount, ${timeSinceLastRender}ms since last)');
//
//     // Move camera to current location
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted && widget.points.isNotEmpty) {
//         final currentLocation = LatLng(
//           widget.points.last.latitude,
//           widget.points.last.longitude,
//         );
//         try {
//           final headingRadians = widget.points.last.heading * 3.14159 / 180;
//           mapController.moveAndRotate(
//             currentLocation,
//             _lastZoom ?? 19,
//             headingRadians,
//           );
//         } catch (e) {
//           print('⚠️  [VisitMapWidget] Error moving camera: $e');
//         }
//       }
//     });
//
//     _lastRenderTime = now;
//     _pendingPointCount = 0;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final points = widget.points;
//
//     if (points.isEmpty) {
//       return Container(
//         height: widget.height,
//         decoration: BoxDecoration(
//           color: Colors.grey[100],
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.grey[300]!),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.location_off, size: 48, color: Colors.grey[400]),
//               const SizedBox(height: 12),
//               Text(
//                 'No location data available',
//                 style: AppTypography.labelLarge(context, color: Colors.grey[600]),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     // CRITICAL FIX: Use direct GPS points only (no OSRM routing)
//     // GPS points are already accurate after Kalman filtering
//     // final polylinePoints = _getPolylinePoints(points);
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (widget.title != null)
//           Padding(
//             padding: const EdgeInsets.only(bottom: 12),
//             child: Text(
//               widget.title!,
//               style: const TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         Container(
//           height: widget.height,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.grey[300]!),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Stack(
//             children: [
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: FlutterMap(
//                   mapController: mapController,
//                   options: MapOptions(
//                     initialCenter: LatLng(
//                       points.first.latitude,
//                       points.first.longitude,
//                     ),
//                     initialZoom: _lastZoom ?? 17,
//                     onMapReady: () {
//                       print('🗺️  [VisitMapWidget] Map ready, fitting bounds...');
//                       Future.delayed(const Duration(milliseconds: 500), _fitBounds);
//                     },
//                     onPositionChanged: (MapCamera camera, bool hasGesture) {
//                       _lastZoom = camera.zoom;
//                     },
//                     // onPositionChanged: (position, hasGesture) {
//                     //   _lastZoom = position.zoom;
//                     // },
//                   ),
//                   children: [
//                     TileLayer(
//                       urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                       userAgentPackageName: 'com.example.tada_tracking_system',
//                       maxNativeZoom: 19,
//                       maxZoom: 25,
//                     ),
//                     // CRITICAL: Polyline shows ACTUAL GPS trail (not OSRM routing)
//                     // PolylineLayer(
//                     //   polylines: [
//                     //     Polyline(
//                     //       points: polylinePoints,
//                     //       // color: Colors.blue,
//                     //       color: AppTheme.kaziRed,
//                     //       strokeWidth: 1.5,
//                     //     ),
//                     //   ],
//                     // ),
//                     PolylineLayer(
//                       simplificationTolerance: 0.5, // Built-in RDP — replaces your manual code
//                       polylines: [
//                         Polyline(
//                           points: _chaikinSmooth(
//                             points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
//                             iterations: 2, // 2 passes = good balance of smooth vs accurate
//                           ),
//                           color: AppTheme.kaziRed,
//                           strokeWidth: 3.0,
//                         ),
//                       ],
//                     ),
//                     // CRITICAL: Markers update in real-time
//                     MarkerLayer(
//                       markers: _buildMarkers(points),
//                     ),
//                   ],
//                 ),
//               ),
//               // Positioned(
//               //   top: 100,
//               //   right: 14,
//               //   child: FloatingActionButton(
//               //     mini: true,
//               //     onPressed: _fitBounds,
//               //     // backgroundColor: Colors.white,
//               //     backgroundColor: AppTheme.kaziPurple,
//               //     child: const Icon(Icons.fit_screen, color: Colors.purple),
//               //   ),
//               // ),
//               Positioned(
//                 top: 40*14,
//                 right: 16,
//                 child: SafeArea(
//                   child: Material(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                     elevation: 4,
//                     child: InkWell(
//                       onTap:  _fitBounds,
//                       borderRadius: BorderRadius.circular(12),
//                       child: Container(
//                         padding: const EdgeInsets.all(10),
//                         child: const Icon(Icons.fit_screen, color: AppTheme.kaziGold, size: 24),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 12),
//         Container(
//           padding: const EdgeInsets.all(12),
//           // decoration: BoxDecoration(
//           //   color: Colors.blue[50],
//           //   borderRadius: BorderRadius.circular(8),
//           //   border: Border.all(color: Colors.blue[200]!),
//           // ),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [AppTheme.kaziPink.withOpacity(0.2), AppTheme.kaziPink.withOpacity(0.05)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppTheme.kaziRed.withOpacity(0.2)),
//           ),
//           child: Row(
//             children: [
//               // Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
//              const Icon(Icons.info_outline_rounded, color: AppTheme.kaziRed, size: 20),
//
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   '${points.length} location points collected',
//                   style: AppTypography.bodySmall(context, color: AppTheme.kaziBlack),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   /// Chaikin's Curve Smoothing Algorithm
//   /// Converts jagged GPS trail into smooth curves
//   /// iterations: 2-3 is ideal for GPS paths (more = smoother but more points)
//   List<LatLng> _chaikinSmooth(List<LatLng> points, {int iterations = 2}) {
//     if (points.length < 3) return points;
//
//     List<LatLng> result = points;
//
//     for (int iter = 0; iter < iterations; iter++) {
//       final List<LatLng> smoothed = [result.first]; // Keep start point
//
//       for (int i = 0; i < result.length - 1; i++) {
//         final p0 = result[i];
//         final p1 = result[i + 1];
//
//         // Q = 75% of p0 + 25% of p1
//         final q = LatLng(
//           0.75 * p0.latitude  + 0.25 * p1.latitude,
//           0.75 * p0.longitude + 0.25 * p1.longitude,
//         );
//
//         // R = 25% of p0 + 75% of p1
//         final r = LatLng(
//           0.25 * p0.latitude  + 0.75 * p1.latitude,
//           0.25 * p0.longitude + 0.75 * p1.longitude,
//         );
//
//         smoothed.add(q);
//         smoothed.add(r);
//       }
//
//       smoothed.add(result.last); // Keep end point
//       result = smoothed;
//     }
//
//     return result;
//   }
//   @override
//   void dispose() {
//     _mapUpdateDebounceTimer?.cancel();
//     mapController.dispose();
//     super.dispose();
//   }
// }
class _VisitMapWidgetContentState extends State<_VisitMapWidgetContent> {
  late MapController mapController;
  double? _lastZoom;
  DateTime? _lastRenderTime;
  int _renderCount = 0;
  Timer? _mapUpdateDebounceTimer;
  static const Duration mapUpdateDebounce = Duration(milliseconds: 500);
  int _pendingPointCount = 0;

  List<LatLng> _cachedSmoothedPoints = [];
  List<Marker> _cachedMarkers = [];
  int _lastCachedPointCount = 0;

  @override
  void initState() {
    super.initState();
    mapController = MapController();
    _lastRenderTime = DateTime.now();

    if(widget.points.isNotEmpty){
      _rebuildCache(widget.points);
    }
    print('[VisitMapWidget] Widget initialized at ${_lastRenderTime!.toIso8601String()}');
  }

  void _rebuildCache(List<LocationData> points){
    if(points.isEmpty){
      _cachedSmoothedPoints = [];
      _cachedMarkers = [];
      _lastCachedPointCount = 0;
      return;
    }

    // Convert to LatLng
    final rawLatLng = points.map((p) => LatLng(p.latitude, p.longitude)).toList();

    // Run Chaikin smoothing (heavy — only runs when point count changes)
    _cachedSmoothedPoints = _chaikinSmooth(rawLatLng, iterations: 2);

    // Build markets (expensive — only runs when point count changes)
    _cachedMarkers = _buildMarkersInternal(points);

    _lastCachedPointCount = points.length;
  }

  LatLngBounds _calculateBounds(List<LocationData> points) {
    if (points.isEmpty) {
      return LatLngBounds(
        const LatLng(0, 0),
        const LatLng(0, 0),
      );
    }

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      minLat = minLat > point.latitude ? point.latitude : minLat;
      maxLat = maxLat < point.latitude ? point.latitude : maxLat;
      minLng = minLng > point.longitude ? point.longitude : minLng;
      maxLng = maxLng < point.longitude ? point.longitude : maxLng;
    }

    return LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );
  }

  void _fitBounds() {
    final points = widget.points;
    if (points.isEmpty) return;

    try {
      final bounds = _calculateBounds(points);
      mapController.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(100),)
      );
    } catch (e) {
      print('⚠️  [VisitMapWidget] Error fitting bounds: $e');
    }
  }

  List<Marker> _buildMarkersInternal(List<LocationData> points) {
    if (points.isEmpty) return [];

    final markers = <Marker>[];

    // ── START MARKER
    markers.add(
      Marker(
        point: LatLng(
          points.first.latitude,
          points.first.longitude,
        ),
        rotate: false,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
              ),
            ],
          ),
          child: const Icon(Icons.location_on, color: Colors.white, size: 20),
        ),
      ),
    );

    // ── CURRENT LOCATION MARKER (navigation arrow)
    final currentPoint = points.last;

    final rawHeading = currentPoint.heading;
    final safeHeading = (rawHeading.isNaN || rawHeading.isInfinite)
        ? 0.0
        : rawHeading;
    markers.add(
      Marker(
        point: LatLng(
          currentPoint.latitude,
          currentPoint.longitude,
        ),
        rotate: false,
        child: Transform.rotate(
          angle: safeHeading * (math.pi /180),
          child: Transform.rotate(
            angle: (currentPoint.heading * 3.14159 / 180),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.kaziRed,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Icon(Icons.navigation, color: Colors.white, size: 24),
            ),
          ),
        ),
      ),
    );

    // ── DESTINATION MARKER
    if (widget.destinationLatitude != null && widget.destinationLongitude != null) {

      final destinationColor = widget.isDestinationReached ? AppTheme.kaziGold : AppTheme.kaziPurple;
      final destinationIcon = widget.isDestinationReached ? Icons.check_circle : Icons.location_on;

      markers.add(
        Marker(
          point: LatLng(
            widget.destinationLatitude!,
            widget.destinationLongitude!,
          ),
          width: 40,
          height: 40,
          rotate: false,
          child: Container(
            decoration: BoxDecoration(
              color: destinationColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              destinationIcon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      );

      print(' [VisitMapWidget] Destination marker added: (${widget.destinationLatitude}, ${widget.destinationLongitude}), reached: ${widget.isDestinationReached}');
    }

    // ── MODE SWITCH MARKERS
    if (widget.modeSwitchMarkers != null && widget.modeSwitchMarkers!.isNotEmpty) {
      markers.addAll(_buildModeSwitchMarkers());
    }

    // ── INTERMEDIATE DOTS
    if(points.length > 2){
      const int maxIntermediateDots = 40;
      final total = points.length - 2;
      final int step = (total / maxIntermediateDots).ceil().clamp(1, total);
      for (int i = 1; i < points.length - 1; i+= step) {
        markers.add(
          Marker(
            point: LatLng(
              points[i].latitude,
              points[i].longitude,
            ),
            width: 10,
            height: 10,
            rotate: false,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.kaziGold,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: const Icon(Icons.circle, color: Colors.blue, size: 1),
            ),
          ),
        );
      }
    }
    return markers;
  }

  /// Build markers for mode switches
  /// PRIVATE→PUBLIC switches display with blue icon
  /// PUBLIC→PRIVATE switches display with red icon
  List<Marker> _buildModeSwitchMarkers() {
    if (widget.modeSwitchMarkers == null || widget.modeSwitchMarkers!.isEmpty) {
      return [];
    }


    return widget.modeSwitchMarkers!.map((switchMarker){
      final markerColor = switchMarker.switchType == 'PRIVATE_TO_PUBLIC'
          ? AppTheme.kaziPurple
          : AppTheme.kaziRed;

      return  Marker(
        point: LatLng(
          switchMarker.latitude,
          switchMarker.longitude,
        ),
        width: 36,
        height: 36,
        rotate: false,
        child: GestureDetector(
          onTap: () => _showMarkerInfo(switchMarker),
          child: Container(
            decoration: BoxDecoration(
              color: markerColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.swap_horiz,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }).toList();
  }

  /// Get the appropriate icon for a mode switch type
  IconData _getMarkerIcon(String switchType) {
    switch (switchType) {
      case 'PRIVATE_TO_PUBLIC':
        return Icons.swap_horiz; // Blue icon for switching to public
      case 'PUBLIC_TO_PRIVATE':
        return Icons.swap_horiz; // Red icon for switching to private
      default:
        return Icons.swap_horiz;
    }
  }

  /// Show information dialog when a mode switch marker is tapped
  void _showMarkerInfo(ModeSwitchMarker marker) {
    final timeFormat = DateFormat('h:mm a');
    final dateFormat = DateFormat('MMM d, yyyy');

    final switchTypeDisplay = marker.switchType == 'PRIVATE_TO_PUBLIC'
        ? 'Switched to PUBLIC Mode'
        : 'Switched to PRIVATE Mode';

    final markerColor = marker.switchType == 'PRIVATE_TO_PUBLIC'
        ? AppTheme.kaziPurple
        : AppTheme.kaziRed;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: markerColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.swap_horiz,
                color: markerColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Mode Switch',
                style: AppTypography.titleMedium(context, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: markerColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    marker.switchType == 'PRIVATE_TO_PUBLIC'
                        ? Icons.directions_bus
                        : Icons.directions_car,
                    color: markerColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      switchTypeDisplay,
                      style: AppTypography.labelLarge(context, color: markerColor, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              Icons.access_time,
              'Time',
              timeFormat.format(marker.timestamp),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.calendar_today,
              'Date',
              dateFormat.format(marker.timestamp),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.location_on,
              'Location',
              '${marker.latitude.toStringAsFixed(6)}, ${marker.longitude.toStringAsFixed(6)}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close',style: AppTypography.labelMedium(context,color: AppTheme.kaziBlack)),
          ),
        ],
      ),
    );
  }

  /// Helper method to build info rows in the marker dialog
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTypography.labelLarge(context, weight: FontWeight.w600,color: AppTheme.kaziBlack),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void didUpdateWidget(_VisitMapWidgetContent oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldLength = oldWidget.points.length;
    final newLength = widget.points.length;

    if (oldLength != newLength && widget.points.isNotEmpty) {
      _pendingPointCount = newLength - oldLength;

      _mapUpdateDebounceTimer?.cancel();
      _mapUpdateDebounceTimer = Timer(mapUpdateDebounce, () {
        if (mounted) {
          _rebuildCache(widget.points);
          _updateMapCamera();
          setState(() {});
        }
      });
    }
  }

  void _updateMapCamera() {
    if (!mounted || widget.points.isEmpty) return;

    final now = DateTime.now();
    _renderCount++;

    // Move camera to current location
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.points.isEmpty) return; 
      
       final lastPoint = widget.points.last;
       final currentLocation = LatLng(lastPoint.latitude, lastPoint.longitude);
       final rawHeading = lastPoint.heading;
        final safeHeading = (rawHeading.isNaN || rawHeading.isInfinite)
            ? 0.0
            : rawHeading;
        final headingRadians = safeHeading * (math.pi / 180);

        try {
           mapController.moveAndRotate(
            currentLocation,
            _lastZoom ?? 19,
            headingRadians,
          );
        } catch (e) {
          try {
            mapController.move(currentLocation, _lastZoom ?? 19);
          } catch (_) {}
        } 
    });

    _lastRenderTime = now;
    _pendingPointCount = 0;
  }

  /// Chaikin's Curve Smoothing Algorithm
  /// Converts jagged GPS trail into smooth curves
  /// iterations: 2-3 is ideal for GPS paths (more = smoother but more points)
  List<LatLng> _chaikinSmooth(List<LatLng> points, {int iterations = 2}) {
    if (points.length < 3) return points;

    List<LatLng> result = points;

    for (int iter = 0; iter < iterations; iter++) {
      final List<LatLng> smoothed = [result.first];

      for (int i = 0; i < result.length - 1; i++) {
        final p0 = result[i];
        final p1 = result[i + 1];

        // Q = 75% of p0 + 25% of p1
        smoothed.add(LatLng(
          0.75 * p0.latitude  + 0.25 * p1.latitude,
          0.75 * p0.longitude + 0.25 * p1.longitude,
        ));

        // R = 25% of p0 + 75% of p1
        smoothed.add(LatLng(
          0.25 * p0.latitude  + 0.75 * p1.latitude,
          0.25 * p0.longitude + 0.75 * p1.longitude,
        ));
      }

      smoothed.add(result.last);
      result = smoothed;
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;

    if (points.isEmpty) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_off, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 12),
              Text(
                'No location data available',
                style: AppTypography.labelLarge(context, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              widget.title!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter: LatLng(
                      points.first.latitude,
                      points.first.longitude,
                    ),
                    initialZoom: _lastZoom ?? 17,
                    onMapReady: () {
                      print('🗺️  [VisitMapWidget] Map ready, fitting bounds...');
                      Future.delayed(const Duration(milliseconds: 500), _fitBounds);
                    },
                    onPositionChanged: (MapCamera camera, bool hasGesture) {
                      _lastZoom = camera.zoom;
                    },

                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.tada_tracking_system',
                      maxNativeZoom: 19,
                      maxZoom: 25,
                    ),
                    PolylineLayer(
                      // simplificationTolerance: 0.5,
                      simplificationTolerance: 0.00003,
                      polylines: [
                        Polyline(
                          points: _cachedSmoothedPoints.isEmpty ? points.map((p) => LatLng(p.latitude, p.longitude)).toList() : _cachedSmoothedPoints,
                          color: AppTheme.kaziRed,
                          strokeWidth: 3.0,
                        ),
                      ],
                    ),

                    MarkerLayer(
                      markers: _cachedMarkers,
                    ),
                  ],
                ),
              ),

              Positioned(
                top: 40*14,
                right: 16,
                child: SafeArea(
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    elevation: 4,
                    child: InkWell(
                      onTap:  _fitBounds,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: const Icon(Icons.fit_screen, color: AppTheme.kaziGold, size: 24),
                      ),
                    ),
                  ),
                ),
              ),


            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.kaziPink.withOpacity(0.2), AppTheme.kaziPink.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.kaziRed.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: AppTheme.kaziRed, size: 20),

              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${points.length} location points collected',
                  style: AppTypography.bodySmall(context, color: AppTheme.kaziBlack),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }



  @override
  void dispose() {
    _mapUpdateDebounceTimer?.cancel();
    mapController.dispose();
    super.dispose();
  }
}
