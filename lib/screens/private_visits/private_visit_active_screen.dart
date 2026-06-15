import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/location_data.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../providers/location_tracking_provider.dart';
import '../../providers/backend_services_provider.dart';
import '../../services/backend/prototype_backend_service.dart';
import '../../widgets/visit_map_widget.dart';
import '../../widgets/visit_timer_display.dart';
import '../../widgets/visit_stats_card.dart';
import '../../widgets/visit_error_display.dart';
import '../../utils/time_formatter.dart';

// Import VisitRouteState for type hints
import '../../providers/visit_route_tracker_provider.dart' show VisitRouteState, LocationTrackingState;


class PrivateVisitActiveScreen extends ConsumerStatefulWidget {
  final double startOdometer;

  const PrivateVisitActiveScreen({
    Key? key,
    required this.startOdometer,
  }) : super(key: key);

  @override
  ConsumerState<PrivateVisitActiveScreen> createState() =>
      _PrivateVisitActiveScreenState();
}

// class _PrivateVisitActiveScreenState
//     extends ConsumerState<PrivateVisitActiveScreen> {
//   late Timer _timer;
//   int _elapsedSeconds = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       // FEATURE FIX: Pass visitId and visitType to distinguish new vs resumed sessions
//       final appState = ref.read(appStateProvider);
//       ref.read(visitRouteTrackerProvider.notifier).startSession(
//         visitId: appState.activeVisitId,
//         visitType: appState.currentVisitType,
//       );
//     });
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (mounted) setState(() => _elapsedSeconds++);
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer.cancel();
//     super.dispose();
//   }
//
//   Future<void> _handleEndVisit() async {
//     final route = ref.read(visitRouteTrackerProvider);
//     final locationTracking = ref.read(locationTrackingProvider);
//
//     // Print statement when user initiates end visit
//     print('═══════════════════════════════════════════════════════════════');
//     print('🛑 END VISIT SESSION INITIATED - PRIVATE VISIT MODE');
//     print('═══════════════════════════════════════════════════════════════');
//     print('⏱️  DURATION: ${formatDuration(_elapsedSeconds)}');
//     print('📍 GPS DISTANCE: ${route.totalKm.toStringAsFixed(2)} km');
//     print('📊 LOCATION POINTS COLLECTED: ${route.points.length}');
//     print('🚀 AVERAGE SPEED: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
//     print('📌 CURRENT ADDRESS: ${locationTracking.currentAddress ?? "Not available"}');
//     print('🎯 Route GPS distance: ${route.totalKm.toStringAsFixed(2)} km');
//     print('🏍️  START ODOMETER: ${widget.startOdometer.toStringAsFixed(2)} km');
//     print('═══════════════════════════════════════════════════════════════');
//
//     _showEndVisitBottomSheet(route, locationTracking);
//   }
//
//   void _showEndVisitBottomSheet(VisitRouteState route, LocationTrackingState locationTracking) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (ctx) => StatefulBuilder(
//         builder: (context, setSheetState) {
//           return Container(
//             padding: EdgeInsets.only(
//               bottom: MediaQuery.of(context).viewInsets.bottom + 24,
//               top: 24,
//               left: 24,
//               right: 24,
//             ),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Handle bar
//                 Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[300],
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Title
//                 Text(
//                   "End Private Visit",
//                   style: AppTypography.titleLarge(context, weight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   "Review your tracking data before ending",
//                   style: AppTypography.labelLarge(context, color: Colors.grey[600]),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Summary Card
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppTheme.primary.withOpacity(0.05),
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(
//                       color: AppTheme.primary.withOpacity(0.2),
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       _buildSummaryRow(
//                         "Starting Odometer",
//                         "${widget.startOdometer.toStringAsFixed(1)} km",
//                         Icons.speed,
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildSummaryRow(
//                         "GPS Distance",
//                         "${route.totalKm.toStringAsFixed(2)} km",
//                         Icons.location_on,
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildSummaryRow(
//                         "Duration",
//                         formatDuration(_elapsedSeconds),
//                         Icons.timer,
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildSummaryRow(
//                         "GPS Samples",
//                         "${route.points.length} points",
//                         Icons.pin_drop,
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Info Box
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.withOpacity(0.05),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: Colors.blue.withOpacity(0.2),
//                     ),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Icon(
//                         Icons.info_outline,
//                         color: Colors.blue[700],
//                         size: 18,
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           'Your odometer reading will be verified against this GPS distance.',
//                           style: AppTypography.bodySmall(context, color: Colors.blue[900]),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Action Buttons
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton(
//                         onPressed: () => Navigator.pop(context),
//                         style: OutlinedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           side: BorderSide(color: Colors.grey[300]!),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: Text(
//                           "Continue Tracking",
//                           style: AppTypography.labelLarge(context, color: AppTheme.textPrimary, weight: FontWeight.w600),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: () async {
//                           _timer.cancel();
//
//                           // Print verification details
//                           print('\n📤 VERIFYING VISIT GEO TRAIL');
//                           print('═══════════════════════════════════════════════════════════════');
//                           print('🕐 VERIFICATION TIME: ${DateTime.now()}');
//                           print('📊 TOTAL POINTS TO VERIFY: ${route.points.length}');
//
//                           try {
//                             // REAL BACKEND: Call GPS verification service
//                             final gpsService = ref.read(gpsVerificationServiceProvider);
//                             final appState = ref.read(appStateProvider);
//
//                             final outcome = await gpsService.verifyGpsTrail(
//                               points: route.points,
//                               visitId: appState.activeVisitId ?? 'unknown',
//                             );
//
//                             // Print verification results
//                             print('✅ VERIFICATION COMPLETE');
//                             print('─────────────────────────────────────────────────────────────');
//                             print('📍 ACCEPTED DISTANCE: ${outcome.acceptedDistanceKm.toStringAsFixed(2)} km');
//                             print('📊 GPS POINTS VERIFIED: ${outcome.pointCount}');
//                             print('🆔 VERIFICATION ID: ${outcome.verificationId}');
//                             print('═══════════════════════════════════════════════════════════════\n');
//
//                             if (!mounted) return;
//
//                             // Close bottom sheet and navigate
//                             Navigator.pop(context);
//
//                             if (!mounted) return;
//
//                             context.go('/private-visit-end', extra: {
//                               'startOdometer': widget.startOdometer,
//                               'geoDistance': outcome.acceptedDistanceKm,
//                               'duration': _elapsedSeconds,
//                             });
//                           } catch (e) {
//                             print('❌ VERIFICATION FAILED: $e');
//
//                             if (!mounted) return;
//
//                             // Close bottom sheet first
//                             Navigator.pop(context);
//
//                             if (!mounted) return;
//
//                             // Show error dialog in main context
//                             showDialog(
//                               context: context,
//                               builder: (ctx) => AlertDialog(
//                                 title: const Text('Verification Failed'),
//                                 content: Text(
//                                   'GPS verification failed: ${e.toString()}\n\nWould you like to retry or continue with estimated distance?',
//                                 ),
//                                 actions: [
//                                   TextButton(
//                                     onPressed: () async {
//                                       Navigator.pop(ctx);
//                                       await ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: true);
//                                       if (mounted) {
//                                         context.go('/private-visit-end', extra: {
//                                           'startOdometer': widget.startOdometer,
//                                           'geoDistance': route.totalKm,
//                                           'duration': _elapsedSeconds,
//                                         });
//                                       }
//                                     },
//                                     child: const Text('Use Estimated'),
//                                   ),
//                                   ElevatedButton(
//                                     onPressed: () {
//                                       Navigator.pop(ctx);
//                                       _handleEndVisit();
//                                     },
//                                     child: const Text('Retry'),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.red,
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           elevation: 0,
//                         ),
//                         child: Text(
//                           "End Visit",
//                           style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.w600),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildSummaryRow(String label, String value, IconData icon) {
//     return Row(
//       children: [
//         Icon(icon, size: 20, color: AppTheme.primary),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: AppTypography.bodySmall(context, color: Colors.grey[600]),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 value,
//                 style: AppTypography.titleMedium(context, weight: FontWeight.bold),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   void _showFullScreenMap(List<LocationData> points) {
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           backgroundColor: Colors.black,
//           appBar: AppBar(
//             title: const Text('Route Map'),
//             backgroundColor: Colors.black,
//             foregroundColor: Colors.white,
//             elevation: 0,
//             leading: IconButton(
//               icon: const Icon(Icons.close),
//               onPressed: () => Navigator.pop(context),
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.my_location),
//                 onPressed: () {
//                   // Trigger map to center on current location
//                   setState(() {});
//                 },
//               ),
//             ],
//           ),
//           body: VisitMapWidget(
//             locationPoints: points,
//             title: 'Full Screen Map',
//             height: MediaQuery.of(context).size.height,
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Watch synchronized providers (Requirement 4.1, 4.2, 4.3)
//     final route = ref.watch(visitRouteTrackerProvider);
//     final locationTracking = ref.watch(locationTrackingProvider);
//     final totalKm = route.totalKm;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Private Visit Tracking'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: AppTheme.textPrimary,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.close),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       backgroundColor: AppTheme.bgLight,
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Status Banner - Modern Design
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [
//                           Colors.red.withOpacity(0.1),
//                           Colors.red.withOpacity(0.05),
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color: Colors.red.withOpacity(0.3),
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           width: 10,
//                           height: 10,
//                           decoration: const BoxDecoration(
//                             color: Colors.red,
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Text(
//                             'Odometer Tracking Active',
//                             style: AppTypography.labelMedium(context, color: Colors.red, weight: FontWeight.w600),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Map Visualization with Full-Screen Button
//                   Stack(
//                     children: [
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(16),
//                         child: VisitMapWidget(
//                           locationPoints: route.points,
//                           title: 'GPS Route Map',
//                           height: 280,
//                         ),
//                       ),
//                       // Full-Screen Map Button
//                       Positioned(
//                         top: 12,
//                         right: 12,
//                         child: Material(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(10),
//                           elevation: 4,
//                           child: InkWell(
//                             onTap: () => _showFullScreenMap(route.points),
//                             borderRadius: BorderRadius.circular(10),
//                             child: Container(
//                               padding: const EdgeInsets.all(10),
//                               child: const Icon(
//                                 Icons.fullscreen,
//                                 color: AppTheme.primary,
//                                 size: 24,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Real-time Stats Card
//                   VisitStatsCard(
//                     distance: route.totalKm,
//                     speed: locationTracking.averageSpeed,
//                     pointCount: route.points.length,
//                     currentAddress: locationTracking.currentAddress,
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Two Column Layout for Odometer and GPS Distance
//                   Row(
//                     children: [
//                       // Starting Odometer
//                       Expanded(
//                         child: Card(
//                           elevation: 0,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                             side: BorderSide(
//                               color: Colors.grey[200]!,
//                             ),
//                           ),
//                           color: Colors.white,
//                           child: Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Icon(
//                                       Icons.speed,
//                                       size: 18,
//                                       color: AppTheme.primary,
//                                     ),
//                                     const SizedBox(width: 8),
//                                     Text(
//                                       'Start Odometer',
//                                       style: AppTypography.bodySmall(context, color: Colors.grey[600]),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Text(
//                                   '${widget.startOdometer.toStringAsFixed(1)} km',
//                                   style: AppTypography.titleLarge(context, color: AppTheme.primary, weight: FontWeight.bold),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       // GPS Distance
//                       Expanded(
//                         child: Card(
//                           elevation: 0,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                             side: BorderSide(
//                               color: Colors.grey[200]!,
//                             ),
//                           ),
//                           color: Colors.white,
//                           child: Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Icon(
//                                       Icons.location_on,
//                                       size: 18,
//                                       color: Colors.green,
//                                     ),
//                                     const SizedBox(width: 8),
//                                     Text(
//                                       'GPS Distance',
//                                       style: AppTypography.bodySmall(context, color: Colors.grey[600]),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Text(
//                                   '${totalKm.toStringAsFixed(2)} km',
//                                   style: AppTypography.titleLarge(context, color: Colors.green, weight: FontWeight.bold),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   '${route.points.length} samples',
//                                   style: AppTypography.labelSmall(context, color: Colors.grey[500]),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Timer Display
//                   VisitTimerDisplay(elapsedSeconds: _elapsedSeconds),
//                   const SizedBox(height: 20),
//
//                   // Info Box
//                   Container(
//                     padding: const EdgeInsets.all(14),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.withOpacity(0.05),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color: Colors.blue.withOpacity(0.2),
//                       ),
//                     ),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Icon(
//                           Icons.info_outline,
//                           color: Colors.blue[700],
//                           size: 18,
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Text(
//                             'Your odometer reading will be verified against GPS distance for accuracy.',
//                             style: AppTypography.bodySmall(context, color: Colors.blue[900]),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 100), // Space for bottom button
//                 ],
//               ),
//             ),
//           ),
//
//           // Floating End Visit Button
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: const Offset(0, -5),
//                   ),
//                 ],
//               ),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: _handleEndVisit,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Icon(Icons.stop_circle_outlined, size: 20),
//                       const SizedBox(width: 10),
//                       Text(
//                         'END VISIT SESSION',
//                         style: AppTypography.titleSmall(context, color: Colors.white, weight: FontWeight.bold),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//
//           // Error Display
//           if (locationTracking.error != null)
//             Positioned(
//               bottom: 80,
//               left: 16,
//               right: 16,
//               child: VisitErrorDisplay(
//                 errorMessage: locationTracking.error!,
//                 onDismiss: () {
//                   ref.read(locationTrackingNotifierProvider.notifier).clearError();
//                 },
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
// }
class _PrivateVisitActiveScreenState
    extends ConsumerState<PrivateVisitActiveScreen> {
  late Timer _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // FEATURE FIX: Pass visitId and visitType to distinguish new vs resumed sessions
      final appState = ref.read(appStateProvider);
      ref.read(visitRouteTrackerProvider.notifier).startSession(
        visitId: appState.activeVisitId,
        visitType: appState.currentVisitType,
      );
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _handleEndVisit() async {
    final route = ref.read(visitRouteTrackerProvider);
    final locationTracking = ref.read(locationTrackingProvider);

    // Print statement when user initiates end visit
    print('═══════════════════════════════════════════════════════════════');
    print('🛑 END VISIT SESSION INITIATED - PRIVATE VISIT MODE');
    print('═══════════════════════════════════════════════════════════════');
    print('⏱️  DURATION: ${formatDuration(_elapsedSeconds)}');
    print('📍 GPS DISTANCE: ${route.totalKm.toStringAsFixed(2)} km');
    print('📊 LOCATION POINTS COLLECTED: ${route.points.length}');
    print('🚀 AVERAGE SPEED: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
    print('📌 CURRENT ADDRESS: ${locationTracking.currentAddress ?? "Not available"}');
    print('🎯 Route GPS distance: ${route.totalKm.toStringAsFixed(2)} km');
    print('🏍️  START ODOMETER: ${widget.startOdometer.toStringAsFixed(2)} km');
    print('═══════════════════════════════════════════════════════════════');

    _showEndVisitBottomSheet(route, locationTracking);
  }

  void _showEndVisitBottomSheet(VisitRouteState route, LocationTrackingState locationTracking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              top: 24,
              left: 24,
              right: 24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  "End Private Visit",
                  style: AppTypography.titleLarge(context, weight: FontWeight.bold),
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2),
                const SizedBox(height: 8),
                Text(
                  "Review your tracking data before ending",
                  style: AppTypography.labelLarge(context, color: Colors.grey[600]),
                ).animate(delay: 100.ms).fadeIn(duration: 300.ms).slideY(begin: 0.2),
                const SizedBox(height: 24),

                // Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.kaziPurple.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.kaziPurple.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildSummaryRow(
                        "Starting Odometer",
                        "${widget.startOdometer.toStringAsFixed(1)} km",
                        Icons.speed,
                        delay: 0,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                        "GPS Distance",
                        "${route.totalKm.toStringAsFixed(2)} km",
                        Icons.location_on,
                        delay: 100,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                        "Duration",
                        formatDuration(_elapsedSeconds),
                        Icons.timer,
                        delay: 200,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                        "GPS Samples",
                        "${route.points.length} points",
                        Icons.pin_drop,
                        delay: 300,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
                const SizedBox(height: 24),

                // Info Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.kaziGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.kaziGold.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.kaziGold,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your odometer reading will be verified against this GPS distance.',
                          style: AppTypography.bodySmall(context, color: AppTheme.kaziBlack),
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 400.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1),
                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey[300]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          "Continue Tracking",
                          style: AppTypography.labelLarge(context, color: AppTheme.textPrimary, weight: FontWeight.w600),
                        ).animate(delay: 500.ms).fadeIn(duration: 300.ms).slideX(begin: -0.1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          _timer.cancel();

                          // Print verification details
                          print('\n📤 VERIFYING VISIT GEO TRAIL');
                          print('═══════════════════════════════════════════════════════════════');
                          print('🕐 VERIFICATION TIME: ${DateTime.now()}');
                          print('📊 TOTAL POINTS TO VERIFY: ${route.points.length}');

                          try {
                            // REAL BACKEND: Call GPS verification service
                            final gpsService = ref.read(gpsVerificationServiceProvider);
                            final appState = ref.read(appStateProvider);

                            final outcome = await gpsService.verifyGpsTrail(
                              points: route.points,
                              visitId: appState.activeVisitId ?? 'unknown',
                            );

                            // Print verification results
                            print('✅ VERIFICATION COMPLETE');
                            print('─────────────────────────────────────────────────────────────');
                            print('📍 ACCEPTED DISTANCE: ${outcome.acceptedDistanceKm.toStringAsFixed(2)} km');
                            print('📊 GPS POINTS VERIFIED: ${outcome.pointCount}');
                            print('🆔 VERIFICATION ID: ${outcome.verificationId}');
                            print('═══════════════════════════════════════════════════════════════\n');

                            if (!mounted) return;

                            // Close bottom sheet and navigate
                            Navigator.pop(context);

                            if (!mounted) return;

                            context.go('/private-visit-end', extra: {
                              'startOdometer': widget.startOdometer,
                              'geoDistance': outcome.acceptedDistanceKm,
                              'duration': _elapsedSeconds,
                            });
                          } catch (e) {
                            print('❌ VERIFICATION FAILED: $e');

                            if (!mounted) return;

                            // Close bottom sheet first
                            Navigator.pop(context);

                            if (!mounted) return;

                            // Show error dialog in main context
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Verification Failed'),
                                content: Text(
                                  'GPS verification failed: ${e.toString()}\n\nWould you like to retry or continue with estimated distance?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      await ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: true);
                                      if (mounted) {
                                        context.go('/private-visit-end', extra: {
                                          'startOdometer': widget.startOdometer,
                                          'geoDistance': route.totalKm,
                                          'duration': _elapsedSeconds,
                                        });
                                      }
                                    },
                                    child: const Text('Use Estimated'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _handleEndVisit();
                                    },
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:  AppTheme.kaziRed,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "End Visit",
                          style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.w600),
                        ).animate(delay: 500.ms).fadeIn(duration: 300.ms).slideX(begin: 0.1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, IconData icon, {int delay = 0}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.kaziPurple),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.bodySmall(context, color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppTypography.titleMedium(context, weight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    ).animate(delay: Duration(milliseconds: delay)).fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  void _showFullScreenMap(List<LocationData> points) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            title: const Text('Route Map'),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.my_location),
                onPressed: () {
                  // Trigger map to center on current location
                  setState(() {});
                },
              ),
            ],
          ),
          body: VisitMapWidget(
            locationPoints: points,
            title: 'Full Screen Map',
            height: MediaQuery.of(context).size.height,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final route = ref.watch(visitRouteTrackerProvider);
    final locationTracking = ref.watch(locationTrackingProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomSheetInitialHeight = screenHeight * 0.32;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ---------- Full Screen Map ----------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            child: VisitMapWidget(
              locationPoints: route.points,
              height: screenHeight,
            ),
          ),

          // ---------- Top Banner (Odometer Tracking Active) ----------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.kaziRed.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Odometer Tracking Active',
                      style: AppTypography.bodySmall(context, color: Colors.white, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---------- Full‑Screen Map Button (Top Right) ----------
          Positioned(
            top: 16,
            right: 16,
            child: SafeArea(
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                elevation: 4,
                child: InkWell(
                  onTap: () => _showFullScreenMap(route.points),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    child: const Icon(Icons.fullscreen, color: AppTheme.kaziPurple, size: 24),
                  ),
                ),
              ),
            ),
          ),

          // ---------- Draggable Bottom Sheet (Trip Details + Actions) ----------
          DraggableScrollableSheet(
            initialChildSize: bottomSheetInitialHeight / screenHeight,
            minChildSize: 0.25,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Trip Title
                        Text(
                          'Private Trip',
                          style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                        ),
                        const SizedBox(height: 16),

                        // Stats Row (Distance, Speed, Points)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.kaziPurple.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem('GPS Dist', '${route.totalKm.toStringAsFixed(2)} km'),
                              // Container(width: 1, height: 30, color: AppTheme.kaziPurple.withOpacity(0.2)),
                              // _buildStatItem('Speed', '${locationTracking.averageSpeed.toStringAsFixed(1)} km/h'),
                              Container(width: 1, height: 30, color: AppTheme.kaziPurple.withOpacity(0.2)),
                              _buildStatItem('Points', '${route.points.length}'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Odometer & GPS Distance Row
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.bgLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.speed, color: AppTheme.kaziRed, size: 20),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Start Odometer',
                                      style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${widget.startOdometer.toStringAsFixed(1)} km',
                                      style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                                    ),
                                  ],
                                ),
                              ),
                              Container(width: 1, height: 50, color: Colors.grey[200]),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Icon(Icons.location_on, color: AppTheme.kaziGold, size: 20),
                                    const SizedBox(height: 6),
                                    Text(
                                      'GPS Distance',
                                      style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${route.totalKm.toStringAsFixed(2)} km',
                                      style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                                    ),
                                    Text(
                                      '${route.points.length} samples',
                                      style: AppTypography.labelSmall(context, color: Colors.grey[500]),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Timer Display
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.bgLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.timer_outlined, color: AppTheme.kaziRed, size: 24),
                              const SizedBox(width: 12),
                              Text(
                                formatDuration(_elapsedSeconds),
                                style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Info Box
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.kaziGold.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, color: AppTheme.kaziGold, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Your odometer reading will be verified against GPS distance for accuracy.',
                                  style: AppTypography.bodySmall(context, color: AppTheme.kaziBlack),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // End Visit Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _handleEndVisit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.kaziRed,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.stop_circle_outlined, size: 20),
                                const SizedBox(width: 10),
                                Text(
                                  'END VISIT SESSION',
                                  style: AppTypography.bodyLarge(context, weight: FontWeight.bold,color: Colors.white).copyWith(letterSpacing: 0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Error Display (still floating above everything)
          if (locationTracking.error != null)
            Positioned(
              bottom: 120,
              left: 16,
              right: 16,
              child: VisitErrorDisplay(
                errorMessage: locationTracking.error!,
                onDismiss: () {
                  ref.read(locationTrackingNotifierProvider.notifier).clearError();
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.labelSmall(context, color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziRed),
        ),
      ],
    );
  }
}