import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../models/odometer_history_entry.dart';
import '../../models/public_segment_cost.dart';
import '../../models/visit.dart';
import '../../models/visit_segment.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/bill_provider.dart';
import '../../services/backend/bi_submission_service.dart';
import '../../services/bill_validator.dart';
import '../../services/core/local_database_service.dart';
import '../../services/core/notification_service.dart';
import '../../services/location/location_service.dart';
import '../../services/visits/reimbursement_service.dart';
import '../../utils/app_utils.dart';
import '../../config/theme.dart';


class MixedModeEndScreen extends ConsumerStatefulWidget {
  final double startOdometer;
  final DateTime startTime;
  final double totalDistance;
  final int publicSegments;
  final int privateSegments;
  final int duration;
  final double totalPrivateDistance;
  final double totalPublicDistance;
  final List<OdometerHistoryEntry> odometerHistory;
  final List<PublicSegmentCost>? finalPublicCosts;

  const MixedModeEndScreen({
    Key? key,
    required this.startOdometer,
    required this.startTime,
    required this.totalDistance,
    required this.publicSegments,
    required this.privateSegments,
    required this.duration,
    required this.totalPrivateDistance,
    required this.totalPublicDistance,
    required this.odometerHistory,
    this.finalPublicCosts,
  }) : super(key: key);

  @override
  ConsumerState<MixedModeEndScreen> createState() =>
      _MixedModeEndScreenState();
}

// class _MixedModeEndScreenState extends ConsumerState<MixedModeEndScreen> {
//   final _endOdometerController = TextEditingController();
//   bool _isEnding = false;
//   String? _odometerImagePath;
//
//   @override
//   void dispose() {
//     _endOdometerController.dispose();
//     super.dispose();
//   }
//
//   void _handleEnd() async {
//     if (_endOdometerController.text.isEmpty) {
//       await NotificationService().showError('Please enter ending odometer reading');
//       return;
//     }
//
//     final endOdometer = double.tryParse(_endOdometerController.text);
//     if (endOdometer == null || endOdometer < 0) {
//       await NotificationService().showError('Please enter a valid odometer reading');
//       return;
//     }
//
//     if (_odometerImagePath == null) {
//       await NotificationService().showError('Ending odometer photo is required');
//       return;
//     }
//
//     // CRITICAL VALIDATION 1: Ending odometer must be >= the LAST odometer reading
//     double lastOdometer = widget.startOdometer;
//     if (widget.odometerHistory.isNotEmpty) {
//       lastOdometer = widget.odometerHistory.last.odometer;
//     }
//
//     if (endOdometer < lastOdometer) {
//       await NotificationService().showError(
//         'Ending odometer (${endOdometer.toStringAsFixed(2)} km) cannot be less than last odometer reading (${lastOdometer.toStringAsFixed(2)} km)',
//       );
//       return;
//     }
//
//     // CRITICAL VALIDATION 2: Validate against PRIVATE GPS distance only
//     final privateGpsDistance = widget.totalPrivateDistance;
//     final odometerDifference = endOdometer - widget.startOdometer;
//
//     final minExpected = privateGpsDistance * 0.7;
//     final maxExpected = privateGpsDistance * 1.3;
//
//     if (odometerDifference < minExpected || odometerDifference > maxExpected) {
//       await NotificationService().showError(
//         'Ending odometer reading (${endOdometer.toStringAsFixed(2)} km) seems incorrect.\n'
//         'Start: ${widget.startOdometer.toStringAsFixed(2)} km\n'
//         'Private GPS Distance: ${privateGpsDistance.toStringAsFixed(2)} km\n'
//         'Expected: ${(widget.startOdometer + privateGpsDistance).toStringAsFixed(2)} km\n'
//         'Please verify your odometer reading.',
//       );
//       return;
//     }
//
//     setState(() => _isEnding = true);
//
//     try {
//       await Future.delayed(const Duration(milliseconds: 500));
//
//       if (mounted) {
//         await NotificationService().showSuccess('Mixed mode ended');
//
//         final currentLocation = await LocationService.getCurrentLocation();
//         final endEntry = OdometerHistoryEntry(
//           timestamp: DateTime.now(),
//           odometer: endOdometer,
//           mode: 'PRIVATE',
//           latitude: currentLocation?.latitude,
//           longitude: currentLocation?.longitude,
//           eventType: 'END',
//         );
//         final updatedHistory = [...widget.odometerHistory, endEntry];
//
//         await Future.delayed(const Duration(milliseconds: 300));
//         if (mounted) {
//           context.push(
//             '/mixed-mode-segment-summary',
//             extra: {
//               'startOdometer': widget.startOdometer,
//               'startTime': widget.startTime,
//               'endOdometer': endOdometer,
//               'totalDistance': widget.totalDistance,
//               'publicSegments': widget.publicSegments,
//               'privateSegments': widget.privateSegments,
//               'duration': widget.duration,
//               'totalPrivateDistance': widget.totalPrivateDistance,
//               'totalPublicDistance': widget.totalPublicDistance,
//               'odometerHistory': updatedHistory,
//               'finalPublicCosts': widget.finalPublicCosts,
//               'endOdometerImage': _odometerImagePath, // Pass the image path
//             },
//           );
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Failed to end: $e');
//         setState(() => _isEnding = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('End Mixed Mode'),
//         elevation: 0,
//         backgroundColor: AppUtils.background,
//         leading: AppUtils.buildBackButton(context),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header Icon
//               Center(
//                 child: Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     color: AppUtils.primary.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(40),
//                   ),
//                   child: const Icon(
//                     Icons.stop_circle,
//                     color: AppUtils.primary,
//                     size: 48,
//                   ),
//                 )
//                     .animate()
//                     .fadeIn(duration: 500.ms)
//                     .scale(begin: const Offset(0.5, 0.5)),
//               ),
//               const SizedBox(height: 24),
//
//               // Title
//               Center(
//                 child: Text(
//                   'End Mixed Mode Visit',
//                   style: AppTypography.headlineSmall(context, weight: FontWeight.bold),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Summary Card
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppUtils.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       _buildDetailRow(
//                         'Starting Odometer',
//                         '${widget.startOdometer.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'GPS Distance',
//                         '${widget.totalDistance.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Public Segments',
//                         widget.publicSegments.toString(),
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Private Segments',
//                         widget.privateSegments.toString(),
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Duration',
//                         _formatDuration(widget.duration),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Distance Breakdown Card
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppUtils.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Distance Breakdown',
//                         style: AppUtils.bodyMedium().copyWith(
//                               fontWeight: FontWeight.w600,
//                               color: AppUtils.textPrimary,
//                             ),
//                       ),
//                       const SizedBox(height: 16),
//                       Row(
//                         children: [
//                           Container(
//                             width: 12,
//                             height: 12,
//                             decoration: BoxDecoration(
//                               color: Colors.red,
//                               borderRadius: BorderRadius.circular(2),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               'Private Distance',
//                               style: AppUtils.bodyMedium(color: AppUtils.textSecondary),
//                             ),
//                           ),
//                           Text(
//                             '${widget.totalPrivateDistance.toStringAsFixed(2)} km',
//                             style: AppUtils.bodyMedium().copyWith(
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.red,
//                                 ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           Container(
//                             width: 12,
//                             height: 12,
//                             decoration: BoxDecoration(
//                               color: Colors.blue,
//                               borderRadius: BorderRadius.circular(2),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               'Public Distance',
//                               style: AppUtils.bodyMedium(color: AppUtils.textSecondary),
//                             ),
//                           ),
//                           Text(
//                             '${widget.totalPublicDistance.toStringAsFixed(2)} km',
//                             style: AppUtils.bodyMedium().copyWith(
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.blue,
//                                 ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               'Total',
//                               style: AppUtils.bodyMedium().copyWith(
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                             ),
//                           ),
//                           Text(
//                             '${(widget.totalPrivateDistance + widget.totalPublicDistance).toStringAsFixed(2)} km',
//                             style: AppUtils.bodyMedium().copyWith(
//                                   fontWeight: FontWeight.w600,
//                                   color: AppUtils.primary,
//                                 ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Ending Odometer Input
//               Text(
//                 'Ending Odometer Reading',
//                 style: AppUtils.bodyMedium().copyWith(
//                       fontWeight: FontWeight.w600,
//                       color: AppUtils.textPrimary,
//                     ),
//               ),
//               const SizedBox(height: 12),
//
//               TextField(
//                 controller: _endOdometerController,
//                 keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                 decoration: InputDecoration(
//                   hintText: 'Enter ending odometer reading (km)',
//                   prefixIcon: const Icon(Icons.speed),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 16,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Odometer Photo Card
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppUtils.border),
//                 ),
//                 color: Colors.white,
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               color: Colors.amber[50],
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: Icon(Icons.camera_alt, size: 20, color: Colors.amber[700]),
//                           ),
//                           const SizedBox(width: 12),
//                           Text(
//                             'Ending Odometer Photo',
//                             style: AppTypography.labelLarge(context, weight: FontWeight.w700),
//                           ),
//                           const SizedBox(width: 8),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                             decoration: BoxDecoration(
//                               color: Colors.red[50],
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: Text(
//                               'Required',
//                               style: AppTypography.caption(context, color: Colors.red[700], weight: FontWeight.w700),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//                       GestureDetector(
//                         onTap: () async {
//                           final result = await context.push(
//                             '/odometer-capture',
//                             extra: {'purpose': 'end'},
//                           );
//                           if (result != null && result is Map) {
//                             setState(() {
//                               _odometerImagePath = result['imagePath'] as String?;
//                             });
//                           }
//                         },
//                         child: Container(
//                           height: 120,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                               color: _odometerImagePath != null
//                                   ? Colors.green.withOpacity(0.5)
//                                   : Colors.grey[300]!,
//                               width: 2,
//                               style: BorderStyle.solid,
//                             ),
//                             borderRadius: BorderRadius.circular(14),
//                             color: _odometerImagePath != null
//                                 ? Colors.green.withOpacity(0.05)
//                                 : Colors.grey[50],
//                           ),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: _odometerImagePath != null
//                                       ? Colors.green[100]
//                                       : Colors.amber[100],
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 child: Icon(
//                                   _odometerImagePath != null
//                                       ? Icons.check_circle
//                                       : Icons.add_a_photo_outlined,
//                                   color: _odometerImagePath != null
//                                       ? Colors.green[700]
//                                       : Colors.amber[700],
//                                   size: 28,
//                                 ),
//                               ),
//                               const SizedBox(height: 10),
//                               Text(
//                                 _odometerImagePath != null
//                                     ? 'Photo captured ✓'
//                                     : 'Tap to capture ending odometer photo',
//                                 style: AppTypography.bodySmall(context,
//                                   weight: FontWeight.w600,
//                                   color: Colors.grey[700],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // End Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isEnding ? null : _handleEnd,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppUtils.primary,
//                     disabledBackgroundColor: AppUtils.primary.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isEnding
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(AppUtils.background),
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Text(
//                           'End Mixed Mode',
//                           style: AppTypography.bodyLarge(context,
//                             color: AppUtils.background,
//                             weight: FontWeight.w600,
//                           ),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: AppUtils.bodyMedium(color: AppUtils.textSecondary),
//         ),
//         Text(
//           value,
//           style: AppUtils.bodyMedium().copyWith(
//                 fontWeight: FontWeight.w600,
//               ),
//         ),
//       ],
//     );
//   }
//
//   String _formatDuration(int seconds) {
//     final hours = seconds ~/ 3600;
//     final minutes = (seconds % 3600) ~/ 60;
//     return '${hours}h ${minutes}m';
//   }
// }

///
// class _MixedModeEndScreenState extends ConsumerState<MixedModeEndScreen> {
//   final _endOdometerController = TextEditingController();
//   bool _isEnding = false;
//   String? _odometerImagePath;
//
//   @override
//   void dispose() {
//     _endOdometerController.dispose();
//     super.dispose();
//   }
//
//   void _handleEnd() async {
//     if (_endOdometerController.text.isEmpty) {
//       await NotificationService().showError('Please enter ending odometer reading');
//       return;
//     }
//
//     final endOdometer = double.tryParse(_endOdometerController.text);
//     if (endOdometer == null || endOdometer < 0) {
//       await NotificationService().showError('Please enter a valid odometer reading');
//       return;
//     }
//
//     if (_odometerImagePath == null) {
//       await NotificationService().showError('Ending odometer photo is required');
//       return;
//     }
//
//     // CRITICAL VALIDATION 1: Ending odometer must be >= the LAST odometer reading
//     double lastOdometer = widget.startOdometer;
//     if (widget.odometerHistory.isNotEmpty) {
//       lastOdometer = widget.odometerHistory.last.odometer;
//     }
//
//     if (endOdometer < lastOdometer) {
//       await NotificationService().showError(
//         'Ending odometer (${endOdometer.toStringAsFixed(2)} km) cannot be less than last odometer reading (${lastOdometer.toStringAsFixed(2)} km)',
//       );
//       return;
//     }
//
//     // CRITICAL VALIDATION 2: Validate against PRIVATE GPS distance only
//     final privateGpsDistance = widget.totalPrivateDistance;
//     final odometerDifference = endOdometer - widget.startOdometer;
//
//     final minExpected = privateGpsDistance * 0.7;
//     final maxExpected = privateGpsDistance * 1.3;
//
//     if (odometerDifference < minExpected || odometerDifference > maxExpected) {
//       await NotificationService().showError(
//         'Ending odometer reading (${endOdometer.toStringAsFixed(2)} km) seems incorrect.\n'
//             'Start: ${widget.startOdometer.toStringAsFixed(2)} km\n'
//             'Private GPS Distance: ${privateGpsDistance.toStringAsFixed(2)} km\n'
//             'Expected: ${(widget.startOdometer + privateGpsDistance).toStringAsFixed(2)} km\n'
//             'Please verify your odometer reading.',
//       );
//       return;
//     }
//
//     setState(() => _isEnding = true);
//
//     try {
//       await Future.delayed(const Duration(milliseconds: 500));
//
//       if (mounted) {
//         await NotificationService().showSuccess('Mixed mode ended');
//
//         final currentLocation = await LocationService.getCurrentLocation();
//         final endEntry = OdometerHistoryEntry(
//           timestamp: DateTime.now(),
//           odometer: endOdometer,
//           mode: 'PRIVATE',
//           latitude: currentLocation?.latitude,
//           longitude: currentLocation?.longitude,
//           eventType: 'END',
//         );
//         final updatedHistory = [...widget.odometerHistory, endEntry];
//
//         await Future.delayed(const Duration(milliseconds: 300));
//         if (mounted) {
//           context.push(
//             '/mixed-mode-segment-summary',
//             extra: {
//               'startOdometer': widget.startOdometer,
//               'startTime': widget.startTime,
//               'endOdometer': endOdometer,
//               'totalDistance': widget.totalDistance,
//               'publicSegments': widget.publicSegments,
//               'privateSegments': widget.privateSegments,
//               'duration': widget.duration,
//               'totalPrivateDistance': widget.totalPrivateDistance,
//               'totalPublicDistance': widget.totalPublicDistance,
//               'odometerHistory': updatedHistory,
//               'finalPublicCosts': widget.finalPublicCosts,
//               'endOdometerImage': _odometerImagePath, // Pass the image path
//             },
//           );
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Failed to end: $e');
//         setState(() => _isEnding = false);
//       }
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isTablet = screenWidth > 600;
//
//     return Scaffold(
//       backgroundColor: AppTheme.bgLight,
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: AppTheme.kaziBlack),
//           onPressed: () => context.pop(),
//         ),
//         title: Text(
//           'Trip Summary',
//           style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
//         ),
//         centerTitle: true,
//       ),
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             physics: const BouncingScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
//             child: Column(
//               children: [
//                 // Hero icon + title
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: AppTheme.kaziGold.withOpacity(0.15),
//                   ),
//                   child: Icon(Icons.directions_car, color: AppTheme.kaziGold, size: 48),
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   'Mixed Mode Visit',
//                   style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
//                 ),
//                 const SizedBox(height: 8),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: AppTheme.kaziPurple.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: Text(
//                     'Ready to finalize',
//                     style: AppTypography.labelMedium(context, color: AppTheme.kaziPurple, weight: FontWeight.w600),
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//
//                 // Two-column metrics (modern dashboard style)
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildMetricCard(
//                         label: 'Total Distance',
//                         value: '${widget.totalDistance.toStringAsFixed(2)} km',
//                         icon: Icons.route,
//                         color: AppTheme.kaziPurple,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: _buildMetricCard(
//                         label: 'Duration',
//                         value: _formatDuration(widget.duration),
//                         icon: Icons.timer,
//                         color: AppTheme.kaziGold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildMetricCard(
//                         label: 'Private Segments',
//                         value: widget.privateSegments.toString(),
//                         icon: Icons.two_wheeler,
//                         color: AppTheme.kaziRed,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: _buildMetricCard(
//                         label: 'Public Segments',
//                         value: widget.publicSegments.toString(),
//                         icon: Icons.directions_bus,
//                         color: AppTheme.kaziPurple,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Distance breakdown as a horizontal stacked bar
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(24),
//                     boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Distance Breakdown',
//                         style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
//                       ),
//                       const SizedBox(height: 16),
//                       // Stacked bar
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(8),
//                         child: Row(
//                           children: [
//                             Container(
//                               height: 8,
//                               width: (widget.totalPrivateDistance / widget.totalDistance) * 200,
//                               color: AppTheme.kaziRed,
//                             ),
//                             Container(
//                               height: 8,
//                               width: (widget.totalPublicDistance / widget.totalDistance) * 200,
//                               color: AppTheme.kaziPurple,
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Row(
//                               children: [
//                                 Container(width: 12, height: 12, color: AppTheme.kaziRed),
//                                 const SizedBox(width: 6),
//                                 Text('Private', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
//                               ],
//                             ),
//                           ),
//                           Text('${widget.totalPrivateDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600)),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Row(
//                               children: [
//                                 Container(width: 12, height: 12, color: AppTheme.kaziPurple),
//                                 const SizedBox(width: 6),
//                                 Text('Public', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
//                               ],
//                             ),
//                           ),
//                           Text('${widget.totalPublicDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600)),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Odometer input card
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(24),
//                     boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Ending Odometer',
//                         style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
//                       ),
//                       const SizedBox(height: 16),
//                       TextField(
//                         controller: _endOdometerController,
//                         keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                         style: AppTypography.bodyLarge(context),
//                         decoration: InputDecoration(
//                           hintText: 'Enter reading in km',
//                           prefixIcon: Icon(Icons.speed, color: AppTheme.kaziRed),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(16),
//                             borderSide: BorderSide.none,
//                           ),
//                           filled: true,
//                           fillColor: AppTheme.bgLight,
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       Text(
//                         'Odometer Photo (Required)',
//                         style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//                       ),
//                       const SizedBox(height: 8),
//                       GestureDetector(
//                         onTap: () async {
//                           final result = await context.push('/odometer-capture', extra: {'purpose': 'end'});
//                           if (result != null && result is Map) {
//                             setState(() => _odometerImagePath = result['imagePath'] as String?);
//                           }
//                         },
//                         child: Container(
//                           height: 100,
//                           decoration: BoxDecoration(
//                             border: Border.all(color: _odometerImagePath != null ? AppTheme.success : AppTheme.border, width: 1.5),
//                             borderRadius: BorderRadius.circular(16),
//                             color: _odometerImagePath != null ? AppTheme.success.withOpacity(0.05) : AppTheme.bgLight,
//                           ),
//                           child: Center(
//                             child: _odometerImagePath != null
//                                 ? Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(Icons.check_circle, color: AppTheme.success),
//                                 const SizedBox(width: 8),
//                                 Text('Photo captured', style: AppTypography.labelMedium(context, color: AppTheme.success)),
//                               ],
//                             )
//                                 : Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(Icons.camera_alt, color: AppTheme.kaziRed),
//                                 const SizedBox(width: 8),
//                                 Text('Tap to capture photo', style: AppTypography.labelMedium(context, color: AppTheme.kaziRed)),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Floating confirm button
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: SafeArea(
//               child: Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -4))],
//                 ),
//                 child: ElevatedButton(
//                   onPressed: _isEnding ? null : _handleEnd,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.kaziRed,
//                     disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                   ),
//                   child: _isEnding
//                       ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
//                       : Text('Confirm & Continue', style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold)),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMetricCard({required String label, required String value, required IconData icon, required Color color}) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: color, size: 28),
//           const SizedBox(height: 8),
//           Text(value, style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
//           Text(label, style: AppTypography.caption(context, color: AppTheme.textSecondary)),
//         ],
//       ),
//     );
//   }
//
//   String _formatDuration(int seconds) {
//     final hours = seconds ~/ 3600;
//     final minutes = (seconds % 3600) ~/ 60;
//     return '${hours}h ${minutes}m';
//   }
// }
/// TEst Slivers
class _MixedModeEndScreenState extends ConsumerState<MixedModeEndScreen> {
  // Odometer & photo
  final _endOdometerController = TextEditingController();
  String? _odometerImagePath;
  bool _isSubmitting = false;
  bool _isOdometerHistoryExpanded = false;

  // Verification data
  String? _verificationStatus; // 'approved' or 'flagged'
  double? _variance;
  List<OdometerHistoryEntry> _updatedOdometerHistory = [];
  double _finalEndOdometer = 0.0;

  @override
  void initState() {
    super.initState();
    _updatedOdometerHistory = List.from(widget.odometerHistory);
    _endOdometerController.addListener(_onOdometerChanged);
  }

  @override
  void dispose() {
    _endOdometerController.removeListener(_onOdometerChanged);
    _endOdometerController.dispose();
    super.dispose();
  }

  void _onOdometerChanged() {
    // Auto‑trigger validation when both odometer and photo are present
    if (_endOdometerController.text.isNotEmpty && _odometerImagePath != null) {
      _performVerification();
    }
  }

  Future<void> _performVerification() async {
    final endOdometer = double.tryParse(_endOdometerController.text);
    if (endOdometer == null) return;

    // Basic validation (same as original)
    double lastOdometer = widget.startOdometer;
    if (widget.odometerHistory.isNotEmpty) {
      lastOdometer = widget.odometerHistory.last.odometer;
    }
    if (endOdometer < lastOdometer) {
      await NotificationService().showError(
        'Ending odometer (${endOdometer.toStringAsFixed(2)} km) cannot be less than last odometer reading (${lastOdometer.toStringAsFixed(2)} km)',
      );
      return;
    }

    final privateGpsDistance = widget.totalPrivateDistance;
    final odometerDifference = endOdometer - widget.startOdometer;
    final minExpected = privateGpsDistance * 0.7;
    final maxExpected = privateGpsDistance * 1.3;
    if (odometerDifference < minExpected || odometerDifference > maxExpected) {
      await NotificationService().showError(
        'Ending odometer reading (${endOdometer.toStringAsFixed(2)} km) seems incorrect.\n'
            'Start: ${widget.startOdometer.toStringAsFixed(2)} km\n'
            'Private GPS Distance: ${privateGpsDistance.toStringAsFixed(2)} km\n'
            'Expected: ${(widget.startOdometer + privateGpsDistance).toStringAsFixed(2)} km\n'
            'Please verify your odometer reading.',
      );
      return;
    }

    // Add end entry to history
    final currentLocation = await LocationService.getCurrentLocation();
    final endEntry = OdometerHistoryEntry(
      timestamp: DateTime.now(),
      odometer: endOdometer,
      mode: 'PRIVATE',
      latitude: currentLocation?.latitude,
      longitude: currentLocation?.longitude,
      eventType: 'END',
    );
    setState(() {
      _updatedOdometerHistory = [...widget.odometerHistory, endEntry];
      _finalEndOdometer = endOdometer;
    });

    // Calculate variance
    final odometerDistance = endOdometer - widget.startOdometer;
    final variance = odometerDistance > 0
        ? ((widget.totalPrivateDistance - odometerDistance) / odometerDistance) * 100
        : 0.0;
    final isWithinTolerance = variance.abs() <= 15;
    setState(() {
      _variance = variance;
      _verificationStatus = isWithinTolerance ? 'approved' : 'flagged';
    });
    if (isWithinTolerance) {
      await NotificationService().showSuccess('Verification passed');
    } else {
      await NotificationService().showWarning('Variance detected: ${variance.toStringAsFixed(2)}%');
    }
  }

  Future<void> _handleSubmit() async {
    if (_endOdometerController.text.isEmpty) {
      await NotificationService().showError('Please enter ending odometer reading');
      return;
    }
    if (_odometerImagePath == null) {
      await NotificationService().showError('Ending odometer photo is required');
      return;
    }
    if (_verificationStatus == null) {
      await NotificationService().showError('Please wait, verification in progress...');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final appState = ref.read(appStateProvider);
      var currentVisit = appState.currentVisit;
      final user = appState.user;
      if (currentVisit == null || user == null) {
        throw Exception('Visit or user data is missing');
      }

      final startOdoImage = await ref.read(appStateProvider.notifier).getStoredStartOdometerImage();
      final odometerDistance = _finalEndOdometer - widget.startOdometer;
      final publicCostTotal =
          widget.finalPublicCosts?.fold(0.0, (sum, cost) => sum + cost.amount) ?? 0.0;
      final endTime = currentVisit.endTime ?? DateTime.now();
      final segments = <VisitSegment>[];

      if (widget.totalPrivateDistance > 0 || odometerDistance > 0) {
        segments.add(VisitSegment(
          id: const Uuid().v4(),
          segmentType: VisitType.private,
          startTime: currentVisit.startTime,
          endTime: endTime,
          gpsDistance: widget.totalPrivateDistance,
          odometerDistance: odometerDistance,
          odometerStart: widget.startOdometer,
          odometerEnd: _finalEndOdometer,
          startOdometerImage: startOdoImage,
          endOdometerImage: _odometerImagePath,
          isActive: false,
          isVerified: true,
        ));
      }
      if (widget.totalPublicDistance > 0 || publicCostTotal > 0) {
        segments.add(VisitSegment(
          id: const Uuid().v4(),
          segmentType: VisitType.public,
          startTime: currentVisit.startTime,
          endTime: endTime,
          gpsDistance: widget.totalPublicDistance,
          publicTransportCost: publicCostTotal,
          publicCosts: widget.finalPublicCosts ?? const [],
          isActive: false,
          isVerified: true,
        ));
      }

      final privateReimbursement = ReimbursementService.calculatePrivateVehicleReimbursement(
        widget.totalPrivateDistance > 0 ? widget.totalPrivateDistance : odometerDistance,
      );
      final reimbursementAmount = publicCostTotal + privateReimbursement;
      final varianceGps = widget.totalPrivateDistance > 0 ? widget.totalPrivateDistance : widget.totalDistance;

      currentVisit = currentVisit.copyWith(
        visitType: VisitType.mixed,
        endTime: endTime,
        status: VisitStatus.completed,
        totalGpsDistance: widget.totalDistance,
        totalOdometerDistance: odometerDistance,
        totalPublicTransportCost: publicCostTotal > 0 ? publicCostTotal : null,
        variancePercentage: BillValidator.calculateVariancePercent(odometerDistance, varianceGps),
        isVarianceAcceptable: _verificationStatus == 'approved',
        reimbursementAmount: reimbursementAmount,
        segments: segments,
      );

      await LocalDatabaseService.saveVisit(currentVisit);
      final result = await BISubmissionService.submitVisitToBI(
        visit: currentVisit,
        officerId: user.id,
        deviceId: appState.deviceId ?? 'unknown',
        receiptImagePath: _odometerImagePath,
      );
      if (!result.success) throw Exception(result.message);

      await ref.read(billBootstrapProvider.future);
      await ref.read(billProvider.notifier).refresh();
      await ref.read(appStateProvider.notifier).archiveCompletedVisit(currentVisit);

      if (mounted) {
        final message = result.hasExceptions!
            ? 'Visit submitted with ${result.exceptionCount} exception(s) for review'
            : 'Visit submitted successfully';
        await NotificationService().showSuccess(message);
      }
      await Future.delayed(const Duration(milliseconds: 1000));
      if (mounted) context.go('/dashboard');
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed to submit: $e');
        setState(() => _isSubmitting = false);
      }
    }
  }

  // ---------- UI Helpers ----------
  Widget _buildMetricCard({required String label, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
          Text(label, style: AppTypography.caption(context, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return '${hours}h ${minutes}m';
  }

  Widget _buildAnimatedOdometerEntry(OdometerHistoryEntry entry, int index) {
    final modeColor = entry.mode == 'PRIVATE' ? AppTheme.kaziRed : AppTheme.kaziPurple;
    final modeIcon = entry.mode == 'PRIVATE' ? Icons.two_wheeler : Icons.directions_bus;
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: modeColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: modeColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: modeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(modeIcon, color: modeColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('h:mm a').format(entry.timestamp), style: AppTypography.labelMedium(context, color: modeColor, weight: FontWeight.w600)),
                    Text('${entry.odometer.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.mode, style: AppTypography.caption(context, color: AppTheme.textSecondary)),
                    Text(_getEventTypeLabel(entry.eventType), style: AppTypography.caption(context, color: AppTheme.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getEventTypeLabel(String eventType) {
    switch (eventType) {
      case 'START': return 'Visit Start';
      case 'SWITCH_TO_PUBLIC': return 'Switch to Public';
      case 'SWITCH_TO_PRIVATE': return 'Switch to Private';
      case 'END': return 'Visit End';
      default: return eventType;
    }
  }

  double _calculateTotalReimbursement() {
    final publicReimbursement = widget.finalPublicCosts?.fold(0.0, (sum, cost) => sum + cost.amount) ?? 0.0;
    final privateReimbursement = widget.totalPrivateDistance * 5.0;
    return publicReimbursement + privateReimbursement;
  }

  @override
  Widget build(BuildContext context) {
    final odometerDistance = _finalEndOdometer - widget.startOdometer;
    final isApproved = _verificationStatus == 'approved';
    final statusColor = isApproved ? AppTheme.kaziGold : AppTheme.kaziRed;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: AppTheme.kaziBlack), onPressed: () => context.pop()),
        title: Text('Mixed Mode Summary', style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        child: Column(
          children: [

            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.kaziPurple.withOpacity(0.1), borderRadius: BorderRadius.circular(30)),
              child: Text(
                _verificationStatus == null ? 'Enter ending odometer & photo' : (_verificationStatus == 'approved' ? 'VERIFIED' : 'FLAGGED FOR REVIEW'),
                style: AppTypography.labelMedium(context, color: _verificationStatus == null ? AppTheme.kaziPurple : statusColor, weight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 28),

            // Two‑column metrics
            Row(
              children: [
                Expanded(child: _buildMetricCard(label: 'Total Distance', value: '${widget.totalDistance.toStringAsFixed(2)} km', icon: Icons.route, color: AppTheme.kaziPurple)),
                const SizedBox(width: 12),
                Expanded(child: _buildMetricCard(label: 'Duration', value: _formatDuration(widget.duration), icon: Icons.timer, color: AppTheme.kaziGold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildMetricCard(label: 'Private Segments', value: widget.privateSegments.toString(), icon: Icons.two_wheeler, color: AppTheme.kaziRed)),
                const SizedBox(width: 12),
                Expanded(child: _buildMetricCard(label: 'Public Segments', value: widget.publicSegments.toString(), icon: Icons.directions_bus, color: AppTheme.kaziPurple)),
              ],
            ),
            const SizedBox(height: 24),

            // Distance breakdown (stacked bar)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Distance Breakdown', style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Container(height: 8, width: (widget.totalPrivateDistance / widget.totalDistance) * 200, color: AppTheme.kaziRed),
                        Container(height: 8, width: (widget.totalPublicDistance / widget.totalDistance) * 200, color: AppTheme.kaziPurple),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: Row(children: [Container(width: 12, height: 12, color: AppTheme.kaziRed), const SizedBox(width: 6), Text('Private', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary))])),
                      Text('${widget.totalPrivateDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Row(children: [Container(width: 12, height: 12, color: AppTheme.kaziPurple), const SizedBox(width: 6), Text('Public', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary))])),
                      Text('${widget.totalPublicDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Reimbursement Breakdown
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reimbursement Breakdown', style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text('Public Reimbursement (Actual Costs)', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)), Text('৳${widget.finalPublicCosts!.fold(0.0, (sum, cost) => sum + cost.amount).toStringAsFixed(2)}', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziPurple))],
                  ),

                    const SizedBox(height: 8),

                  if (widget.finalPublicCosts != null && widget.finalPublicCosts!.isNotEmpty) ...[
                    ...widget.finalPublicCosts!.map((cost) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(cost.description, style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)), Text('৳${cost.amount.toStringAsFixed(2)}', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziPurple))]),
                    )),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('Public Distance', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)), Text('${widget.totalPublicDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziPurple))],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('Public Reimbursement (No costs)', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)), const Text('৳0.00', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.kaziPurple))],
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text('Private Reimbursement (৳5.0/km)', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)), Text('৳${(widget.totalPrivateDistance * 5.0).toStringAsFixed(2)}', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziRed))],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text('Private Distance', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)), Text('${widget.totalPrivateDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziRed))],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text('Total Reimbursement', style: AppTypography.titleSmall(context, weight: FontWeight.bold)), Text('৳${_calculateTotalReimbursement().toStringAsFixed(2)}', style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziGold))],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Odometer history (collapsible)
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Column(
                children: [
                  InkWell(
                    onTap: () => setState(() => _isOdometerHistoryExpanded = !_isOdometerHistoryExpanded),
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.history, color: AppTheme.kaziGold),
                              const SizedBox(width: 12),
                              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Odometer History', style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)), Text('${_updatedOdometerHistory.length} entries', style: AppTypography.caption(context, color: AppTheme.textSecondary))]),
                            ],
                          ),
                          Icon(_isOdometerHistoryExpanded ? Icons.expand_less : Icons.expand_more, color: AppTheme.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  if (_isOdometerHistoryExpanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        children: _updatedOdometerHistory.asMap().entries.map((entry) => _buildAnimatedOdometerEntry(entry.value, entry.key)).toList(),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Variance (only shown after verification)
            if (_variance != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))]),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('Variance', style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary)), Text('${_variance?.toStringAsFixed(2) ?? '--'}%', style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: statusColor))],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: (_variance?.abs() ?? 0) / 30, backgroundColor: Colors.grey[200], color: statusColor, borderRadius: BorderRadius.circular(4)),
                    const SizedBox(height: 8),
                    Text('Tolerance: ±15%', style: AppTypography.caption(context, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            if (_verificationStatus == 'flagged')
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.kaziRed.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.kaziRed.withOpacity(0.3))),
                child: Row(children: [Icon(Icons.info_outline, color: AppTheme.kaziRed), const SizedBox(width: 12), Expanded(child: Text('An exception has been created for this visit due to variance exceeding tolerance. BI team will review.', style: AppTypography.bodySmall(context, color: AppTheme.kaziRed)))]),
              ),

            // Odometer input + photo (always visible)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ending Odometer', style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
                  const SizedBox(height: 16),
                  Text('Odometer Photo (Required)', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final result = await context.push('/odometer-capture', extra: {'purpose': 'end'});
                      if (result != null && result is Map) setState(() => _odometerImagePath = result['imagePath'] as String?);
                    },
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        border: Border.all(color: _odometerImagePath != null ? AppTheme.success : AppTheme.border, width: 1.5),
                        borderRadius: BorderRadius.circular(16),
                        color: _odometerImagePath != null ? AppTheme.success.withOpacity(0.05) : AppTheme.bgLight,
                      ),
                      child: Center(
                        child: _odometerImagePath != null
                            ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.check_circle, color: AppTheme.success), const SizedBox(width: 8), Text('Photo captured', style: AppTypography.labelMedium(context, color: AppTheme.success))])
                            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt, color: AppTheme.kaziRed), const SizedBox(width: 8), Text('Tap to capture photo', style: AppTypography.labelMedium(context, color: AppTheme.kaziRed))]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _endOdometerController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: AppTypography.bodyLarge(context),
                    decoration: InputDecoration(
                      hintText: 'Enter reading in km',
                      prefixIcon: Icon(Icons.speed, color: AppTheme.kaziRed),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: AppTheme.bgLight,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),


                ],
              ),
            ),
            const SizedBox(height: 24),




          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: ElevatedButton(
        onPressed: (_verificationStatus == null || _isSubmitting) ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.kaziGold,
          disabledBackgroundColor: AppTheme.kaziGold.withOpacity(0.5),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: _isSubmitting
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
            : const Text('Submit to BI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}