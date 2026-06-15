import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../models/visit.dart';
import '../../models/visit_segment.dart';
import '../../models/odometer_history_entry.dart';
import '../../models/public_segment_cost.dart';
import '../../providers/bill_provider.dart';
import '../../providers/app_state_provider.dart';
import '../../services/bill_validator.dart';
import '../../services/core/local_database_service.dart';
import '../../services/core/notification_service.dart';
import '../../services/backend/bi_submission_service.dart';
import '../../services/visits/reimbursement_service.dart';


class MixedModeFinalSummaryScreen extends ConsumerStatefulWidget {
  final double startOdometer;
  final DateTime startTime;
  final double endOdometer;
  final double totalDistance;
  final int publicSegments;
  final int privateSegments;
  final int duration;
  final double totalPrivateDistance;
  final double totalPublicDistance;
  final double? variance;
  final String? verificationStatus;
  final List<OdometerHistoryEntry> odometerHistory;
  final List<PublicSegmentCost>? finalPublicCosts;
  final String? endOdometerImage;

  const MixedModeFinalSummaryScreen({
    Key? key,
    required this.startOdometer,
    required this.startTime,
    required this.endOdometer,
    required this.totalDistance,
    required this.publicSegments,
    required this.privateSegments,
    required this.duration,
    required this.totalPrivateDistance,
    required this.totalPublicDistance,
    this.variance,
    this.verificationStatus,
    required this.odometerHistory,
    this.finalPublicCosts,
    this.endOdometerImage,
  }) : super(key: key);

  @override
  ConsumerState<MixedModeFinalSummaryScreen> createState() =>
      _MixedModeFinalSummaryScreenState();
}

// class _MixedModeFinalSummaryScreenState
//     extends ConsumerState<MixedModeFinalSummaryScreen> {
//   bool _isSubmitting = false;
//   bool _isOdometerHistoryExpanded = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _validateOdometerHistory();
//   }
//
//   /// Validate odometer history preservation (Task 17.5)
//   void _validateOdometerHistory() {
//     // Validate odometer history is not empty
//     if (widget.odometerHistory.isEmpty) {
//       print('WARNING: Odometer history is empty');
//       return;
//     }
//
//     // Validate minimum 2 entries (start and end)
//     if (widget.odometerHistory.length < 2) {
//       print('WARNING: Odometer history has less than 2 entries: ${widget.odometerHistory.length}');
//       return;
//     }
//
//     // Validate chronological order
//     for (int i = 1; i < widget.odometerHistory.length; i++) {
//       if (widget.odometerHistory[i].timestamp.isBefore(widget.odometerHistory[i - 1].timestamp)) {
//         print('WARNING: Odometer history entries are not in chronological order');
//         return;
//       }
//     }
//
//     print('✓ Odometer history validation passed: ${widget.odometerHistory.length} entries');
//   }
//
//   Future<void> _handleSubmit() async {
//     setState(() => _isSubmitting = true);
//
//     try {
//       // Get current visit from app state
//       final appState = ref.read(appStateProvider);
//       var currentVisit = appState.currentVisit;
//       final user = appState.user;
//
//       if (currentVisit == null || user == null) {
//         throw Exception('Visit or user data is missing');
//       }
//
//       // Get stored start odometer image
//       final startOdoImage = await ref.read(appStateProvider.notifier).getStoredStartOdometerImage();
//
//       // Build segment + reimbursement data for bill mirror
//       final odometerDistance = widget.endOdometer - widget.startOdometer;
//       final publicCostTotal =
//           widget.finalPublicCosts?.fold(0.0, (sum, cost) => sum + cost.amount) ?? 0.0;
//       final endTime = currentVisit.endTime ?? DateTime.now();
//       final segments = <VisitSegment>[];
//
//       if (widget.totalPrivateDistance > 0 || odometerDistance > 0) {
//         segments.add(VisitSegment(
//           id: const Uuid().v4(),
//           segmentType: VisitType.private,
//           startTime: currentVisit.startTime,
//           endTime: endTime,
//           gpsDistance: widget.totalPrivateDistance,
//           odometerDistance: odometerDistance,
//           odometerStart: widget.startOdometer,
//           odometerEnd: widget.endOdometer,
//           startOdometerImage: startOdoImage,
//           endOdometerImage: widget.endOdometerImage,
//           isActive: false,
//           isVerified: true,
//         ));
//       }
//
//       if (widget.totalPublicDistance > 0 || publicCostTotal > 0) {
//         segments.add(VisitSegment(
//           id: const Uuid().v4(),
//           segmentType: VisitType.public,
//           startTime: currentVisit.startTime,
//           endTime: endTime,
//           gpsDistance: widget.totalPublicDistance,
//           publicTransportCost: publicCostTotal,
//           publicCosts: widget.finalPublicCosts ?? const [],
//           isActive: false,
//           isVerified: true,
//         ));
//       }
//
//       final privateReimbursement = ReimbursementService.calculatePrivateVehicleReimbursement(
//         widget.totalPrivateDistance > 0 ? widget.totalPrivateDistance : odometerDistance,
//       );
//       final reimbursementAmount = publicCostTotal + privateReimbursement;
//       final varianceGps = widget.totalPrivateDistance > 0
//           ? widget.totalPrivateDistance
//           : widget.totalDistance;
//
//       currentVisit = currentVisit.copyWith(
//         visitType: VisitType.mixed,
//         endTime: endTime,
//         status: VisitStatus.completed,
//         totalGpsDistance: widget.totalDistance,
//         totalOdometerDistance: odometerDistance,
//         totalPublicTransportCost: publicCostTotal > 0 ? publicCostTotal : null,
//         variancePercentage: BillValidator.calculateVariancePercent(
//           odometerDistance,
//           varianceGps,
//         ),
//         isVarianceAcceptable: widget.verificationStatus == 'approved',
//         reimbursementAmount: reimbursementAmount,
//         segments: segments,
//       );
//
//       print('═══════════════════════════════════════════════════════════════');
//       print('📊 MIXED MODE SUBMISSION');
//       print('═══════════════════════════════════════════════════════════════');
//       print('📍 Odometer distance: ${odometerDistance.toStringAsFixed(2)} km');
//       print('📍 Start Odo Image: $startOdoImage');
//       print('📍 End Odo Image: ${widget.endOdometerImage}');
//       print('📍 Private GPS: ${widget.totalPrivateDistance.toStringAsFixed(2)} km');
//       print('📍 Public GPS: ${widget.totalPublicDistance.toStringAsFixed(2)} km');
//       print('💰 Public costs: ৳${publicCostTotal.toStringAsFixed(2)}');
//       print('💰 Total reimbursement: ৳${reimbursementAmount.toStringAsFixed(2)}');
//       print('📍 Segments: ${segments.length}');
//       print('═══════════════════════════════════════════════════════════════');
//
//       await LocalDatabaseService.saveVisit(currentVisit);
//
//       // Submit to BI system - Passing endOdometerImage as receiptImagePath for the submission record
//       final result = await BISubmissionService.submitVisitToBI(
//         visit: currentVisit,
//         officerId: user.id,
//         deviceId: appState.deviceId ?? 'unknown',
//         receiptImagePath: widget.endOdometerImage,
//       );
//
//       if (!result.success) {
//         throw Exception(result.message);
//       }
//
//       await ref.read(billBootstrapProvider.future);
//       await ref.read(billProvider.notifier).refresh();
//
//       // Archive finalized visit (segments, reimbursement) for dashboard history.
//       await ref.read(appStateProvider.notifier).archiveCompletedVisit(
//             currentVisit,
//           );
//
//       // Show success notification with submission details
//       if (mounted) {
//         final message = result.hasExceptions!
//             ? 'Visit submitted with ${result.exceptionCount} exception(s) for review'
//             : 'Visit submitted successfully';
//
//         await NotificationService().showSuccess(message);
//       }
//
//       // Wait for state updates to fully propagate through Riverpod
//       // This ensures activeVisitId is null before router evaluates redirect
//       await Future.delayed(const Duration(milliseconds: 1000));
//
//       if (mounted) {
//         // Navigate to dashboard - state should be fully cleared by now
//         // Using go to navigate to dashboard
//         context.go('/dashboard');
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Failed to submit: $e');
//         setState(() => _isSubmitting = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final odometerDistance = widget.endOdometer - widget.startOdometer;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mixed Mode Summary'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Success Icon
//               Center(
//                 child: Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     color: Colors.purple.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(40),
//                   ),
//                   child: const Icon(
//                     Icons.check_circle,
//                     color: Colors.purple,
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
//                   'Mixed Mode Completed',
//                   style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Details Card
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppTheme.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       _buildDetailRow(
//                         'Mode',
//                         'Mixed / Multi-segment',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Start Time',
//                         _formatDateTime(widget.startTime),
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Starting Odometer',
//                         '${widget.startOdometer.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Ending Odometer',
//                         '${widget.endOdometer.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Odometer Distance',
//                         '${odometerDistance.toStringAsFixed(2)} km',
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
//                         'Variance',
//                         '${widget.variance?.toStringAsFixed(2) ?? '--'}%',
//                         valueColor: widget.verificationStatus == 'approved'
//                             ? Colors.green
//                             : Colors.orange,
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
//               // Segment Breakdown
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppTheme.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             width: 40,
//                             height: 40,
//                             decoration: BoxDecoration(
//                               color: Colors.blue.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: const Icon(
//                               Icons.taxi_alert,
//                               color: Colors.blue,
//                               size: 20,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildDetailRow(
//                               'Public Segments',
//                               widget.publicSegments.toString(),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           Container(
//                             width: 40,
//                             height: 40,
//                             decoration: BoxDecoration(
//                               color: Colors.red.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: const Icon(
//                               Icons.two_wheeler,
//                               color: Colors.red,
//                               size: 20,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildDetailRow(
//                               'Private Segments',
//                               widget.privateSegments.toString(),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Odometer History Section (Task 18.1 & 18.2)
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppTheme.border),
//                 ),
//                 child: Column(
//                   children: [
//                     InkWell(
//                       onTap: () {
//                         setState(() {
//                           _isOdometerHistoryExpanded = !_isOdometerHistoryExpanded;
//                         });
//                       },
//                       child: Padding(
//                         padding: const EdgeInsets.all(20),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Row(
//                               children: [
//                                 Container(
//                                   width: 40,
//                                   height: 40,
//                                   decoration: BoxDecoration(
//                                     color: Colors.purple.withOpacity(0.1),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: const Icon(
//                                     Icons.history,
//                                     color: Colors.purple,
//                                     size: 20,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Odometer History',
//                                       style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                     ),
//                                     Text(
//                                       '${widget.odometerHistory.length} entries',
//                                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                             color: AppTheme.textSecondary,
//                                           ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             Icon(
//                               _isOdometerHistoryExpanded
//                                   ? Icons.expand_less
//                                   : Icons.expand_more,
//                               color: AppTheme.textSecondary,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     if (_isOdometerHistoryExpanded) ...[
//                       const Divider(height: 1),
//                       Padding(
//                         padding: const EdgeInsets.all(20),
//                         child: Column(
//                           children: widget.odometerHistory.map((entry) {
//                             return Padding(
//                               padding: const EdgeInsets.only(bottom: 12),
//                               child: _buildOdometerHistoryEntry(entry),
//                             );
//                           }).toList(),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Status Box
//               if (widget.verificationStatus != 'approved')
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.orange.withOpacity(0.05),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: Colors.orange.withOpacity(0.2),
//                     ),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Icon(
//                         Icons.info_outline,
//                         color: Colors.orange,
//                         size: 20,
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           'An exception has been created for this visit due to variance exceeding tolerance. BI team will review.',
//                           style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                 color: Colors.orange[900],
//                               ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               const SizedBox(height: 32),
//
//               // Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isSubmitting ? null : _handleSubmit,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.purple,
//                     disabledBackgroundColor: Colors.purple.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isSubmitting
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(Colors.white),
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Text(
//                           'Submit to BI',
//                           style: AppTypography.bodyLarge(context,
//                             color: Colors.white,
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
//   Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 color: AppTheme.textSecondary,
//               ),
//         ),
//         Text(
//           value,
//           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 fontWeight: FontWeight.w600,
//                 color: valueColor,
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
//
//   String _formatDateTime(DateTime dateTime) {
//     // Format as ISO 8601: 2024-01-15T10:30:00
//     return dateTime.toIso8601String().split('.')[0];
//   }
//
//   /// Build a single odometer history entry widget (Task 18.1 & 18.2)
//   Widget _buildOdometerHistoryEntry(OdometerHistoryEntry entry) {
//     // Format timestamp in human-readable format (e.g., "10:30 AM")
//     final timeFormat = DateFormat('h:mm a');
//     final formattedTime = timeFormat.format(entry.timestamp);
//
//     // Determine color based on mode (red for PRIVATE, blue for PUBLIC)
//     final modeColor = entry.mode == 'PRIVATE' ? Colors.red : Colors.blue;
//     final modeIcon = entry.mode == 'PRIVATE' ? Icons.two_wheeler : Icons.taxi_alert;
//
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: modeColor.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(
//           color: modeColor.withOpacity(0.2),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 32,
//             height: 32,
//             decoration: BoxDecoration(
//               color: modeColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(
//               modeIcon,
//               color: modeColor,
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       formattedTime,
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                             fontWeight: FontWeight.w600,
//                             color: modeColor,
//                           ),
//                     ),
//                     Text(
//                       '${entry.odometer.toStringAsFixed(2)} km',
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                             fontWeight: FontWeight.w600,
//                           ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       entry.mode,
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                             color: AppTheme.textSecondary,
//                             fontSize: 11,
//                           ),
//                     ),
//                     Text(
//                       _getEventTypeLabel(entry.eventType),
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                             color: AppTheme.textSecondary,
//                             fontSize: 11,
//                           ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// Get human-readable label for event type
//   String _getEventTypeLabel(String eventType) {
//     switch (eventType) {
//       case 'START':
//         return 'Visit Start';
//       case 'SWITCH_TO_PUBLIC':
//         return 'Switch to Public';
//       case 'SWITCH_TO_PRIVATE':
//         return 'Switch to Private';
//       case 'END':
//         return 'Visit End';
//       default:
//         return eventType;
//     }
//   }
// }


class _MixedModeFinalSummaryScreenState
    extends ConsumerState<MixedModeFinalSummaryScreen> {
  bool _isSubmitting = false;
  bool _isOdometerHistoryExpanded = false;

  @override
  void initState() {
    super.initState();
    _validateOdometerHistory();
  }

  /// Validate odometer history preservation (Task 17.5)
  void _validateOdometerHistory() {
    // Validate odometer history is not empty
    if (widget.odometerHistory.isEmpty) {
      print('WARNING: Odometer history is empty');
      return;
    }

    // Validate minimum 2 entries (start and end)
    if (widget.odometerHistory.length < 2) {
      print('WARNING: Odometer history has less than 2 entries: ${widget.odometerHistory.length}');
      return;
    }

    // Validate chronological order
    for (int i = 1; i < widget.odometerHistory.length; i++) {
      if (widget.odometerHistory[i].timestamp.isBefore(widget.odometerHistory[i - 1].timestamp)) {
        print('WARNING: Odometer history entries are not in chronological order');
        return;
      }
    }

    print('✓ Odometer history validation passed: ${widget.odometerHistory.length} entries');
  }

  Future<void> _handleSubmit() async {
    setState(() => _isSubmitting = true);

    try {
      // Get current visit from app state
      final appState = ref.read(appStateProvider);
      var currentVisit = appState.currentVisit;
      final user = appState.user;

      if (currentVisit == null || user == null) {
        throw Exception('Visit or user data is missing');
      }

      // Get stored start odometer image
      final startOdoImage = await ref.read(appStateProvider.notifier).getStoredStartOdometerImage();

      // Build segment + reimbursement data for bill mirror
      final odometerDistance = widget.endOdometer - widget.startOdometer;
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
          odometerEnd: widget.endOdometer,
          startOdometerImage: startOdoImage,
          endOdometerImage: widget.endOdometerImage,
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
      final varianceGps = widget.totalPrivateDistance > 0
          ? widget.totalPrivateDistance
          : widget.totalDistance;

      currentVisit = currentVisit.copyWith(
        visitType: VisitType.mixed,
        endTime: endTime,
        status: VisitStatus.completed,
        totalGpsDistance: widget.totalDistance,
        totalOdometerDistance: odometerDistance,
        totalPublicTransportCost: publicCostTotal > 0 ? publicCostTotal : null,
        variancePercentage: BillValidator.calculateVariancePercent(
          odometerDistance,
          varianceGps,
        ),
        isVarianceAcceptable: widget.verificationStatus == 'approved',
        reimbursementAmount: reimbursementAmount,
        segments: segments,
      );

      print('═══════════════════════════════════════════════════════════════');
      print('📊 MIXED MODE SUBMISSION');
      print('═══════════════════════════════════════════════════════════════');
      print('📍 Odometer distance: ${odometerDistance.toStringAsFixed(2)} km');
      print('📍 Start Odo Image: $startOdoImage');
      print('📍 End Odo Image: ${widget.endOdometerImage}');
      print('📍 Private GPS: ${widget.totalPrivateDistance.toStringAsFixed(2)} km');
      print('📍 Public GPS: ${widget.totalPublicDistance.toStringAsFixed(2)} km');
      print('💰 Public costs: ৳${publicCostTotal.toStringAsFixed(2)}');
      print('💰 Total reimbursement: ৳${reimbursementAmount.toStringAsFixed(2)}');
      print('📍 Segments: ${segments.length}');
      print('═══════════════════════════════════════════════════════════════');

      await LocalDatabaseService.saveVisit(currentVisit);

      // Submit to BI system - Passing endOdometerImage as receiptImagePath for the submission record
      final result = await BISubmissionService.submitVisitToBI(
        visit: currentVisit,
        officerId: user.id,
        deviceId: appState.deviceId ?? 'unknown',
        receiptImagePath: widget.endOdometerImage,
      );

      if (!result.success) {
        throw Exception(result.message);
      }

      await ref.read(billBootstrapProvider.future);
      await ref.read(billProvider.notifier).refresh();

      // Archive finalized visit (segments, reimbursement) for dashboard history.
      await ref.read(appStateProvider.notifier).archiveCompletedVisit(
        currentVisit,
      );

      // Show success notification with submission details
      if (mounted) {
        final message = result.hasExceptions!
            ? 'Visit submitted with ${result.exceptionCount} exception(s) for review'
            : 'Visit submitted successfully';

        await NotificationService().showSuccess(message);
      }

      // Wait for state updates to fully propagate through Riverpod
      // This ensures activeVisitId is null before router evaluates redirect
      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        // Navigate to dashboard - state should be fully cleared by now
        // Using go to navigate to dashboard
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed to submit: $e');
        setState(() => _isSubmitting = false);
      }
    }
  }

//   @override
//   Widget build(BuildContext context) {
//     final odometerDistance = widget.endOdometer - widget.startOdometer;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mixed Mode Summary'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Success Icon
//               Center(
//                 child: Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     color: Colors.purple.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(40),
//                   ),
//                   child: const Icon(
//                     Icons.check_circle,
//                     color: Colors.purple,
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
//                   'Mixed Mode Completed',
//                   style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Details Card
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppTheme.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       _buildDetailRow(
//                         'Mode',
//                         'Mixed / Multi-segment',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Start Time',
//                         _formatDateTime(widget.startTime),
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Starting Odometer',
//                         '${widget.startOdometer.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Ending Odometer',
//                         '${widget.endOdometer.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Odometer Distance',
//                         '${odometerDistance.toStringAsFixed(2)} km',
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
//                         'Variance',
//                         '${widget.variance?.toStringAsFixed(2) ?? '--'}%',
//                         valueColor: widget.verificationStatus == 'approved'
//                             ? Colors.green
//                             : Colors.orange,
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
//               // Segment Breakdown
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppTheme.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             width: 40,
//                             height: 40,
//                             decoration: BoxDecoration(
//                               color: Colors.blue.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: const Icon(
//                               Icons.taxi_alert,
//                               color: Colors.blue,
//                               size: 20,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildDetailRow(
//                               'Public Segments',
//                               widget.publicSegments.toString(),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           Container(
//                             width: 40,
//                             height: 40,
//                             decoration: BoxDecoration(
//                               color: Colors.red.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: const Icon(
//                               Icons.two_wheeler,
//                               color: Colors.red,
//                               size: 20,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildDetailRow(
//                               'Private Segments',
//                               widget.privateSegments.toString(),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Odometer History Section (Task 18.1 & 18.2)
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppTheme.border),
//                 ),
//                 child: Column(
//                   children: [
//                     InkWell(
//                       onTap: () {
//                         setState(() {
//                           _isOdometerHistoryExpanded = !_isOdometerHistoryExpanded;
//                         });
//                       },
//                       child: Padding(
//                         padding: const EdgeInsets.all(20),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Row(
//                               children: [
//                                 Container(
//                                   width: 40,
//                                   height: 40,
//                                   decoration: BoxDecoration(
//                                     color: Colors.purple.withOpacity(0.1),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: const Icon(
//                                     Icons.history,
//                                     color: Colors.purple,
//                                     size: 20,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Odometer History',
//                                       style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                     Text(
//                                       '${widget.odometerHistory.length} entries',
//                                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                         color: AppTheme.textSecondary,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             Icon(
//                               _isOdometerHistoryExpanded
//                                   ? Icons.expand_less
//                                   : Icons.expand_more,
//                               color: AppTheme.textSecondary,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     if (_isOdometerHistoryExpanded) ...[
//                       const Divider(height: 1),
//                       Padding(
//                         padding: const EdgeInsets.all(20),
//                         child: Column(
//                           children: widget.odometerHistory.map((entry) {
//                             return Padding(
//                               padding: const EdgeInsets.only(bottom: 12),
//                               child: _buildOdometerHistoryEntry(entry),
//                             );
//                           }).toList(),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Status Box
//               if (widget.verificationStatus != 'approved')
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.orange.withOpacity(0.05),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: Colors.orange.withOpacity(0.2),
//                     ),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Icon(
//                         Icons.info_outline,
//                         color: Colors.orange,
//                         size: 20,
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           'An exception has been created for this visit due to variance exceeding tolerance. BI team will review.',
//                           style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                             color: Colors.orange[900],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               const SizedBox(height: 32),
//
//               // Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isSubmitting ? null : _handleSubmit,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.purple,
//                     disabledBackgroundColor: Colors.purple.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isSubmitting
//                       ? const SizedBox(
//                     height: 20,
//                     width: 20,
//                     child: CircularProgressIndicator(
//                       valueColor:
//                       AlwaysStoppedAnimation<Color>(Colors.white),
//                       strokeWidth: 2,
//                     ),
//                   )
//                       : Text(
//                     'Submit to BI',
//                     style: AppTypography.bodyLarge(context,
//                       color: Colors.white,
//                       weight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//             color: AppTheme.textSecondary,
//           ),
//         ),
//         Text(
//           value,
//           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//             fontWeight: FontWeight.w600,
//             color: valueColor,
//           ),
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
//
//   String _formatDateTime(DateTime dateTime) {
//     // Format as ISO 8601: 2024-01-15T10:30:00
//     return dateTime.toIso8601String().split('.')[0];
//   }
//
//   /// Build a single odometer history entry widget (Task 18.1 & 18.2)
//   Widget _buildOdometerHistoryEntry(OdometerHistoryEntry entry) {
//     // Format timestamp in human-readable format (e.g., "10:30 AM")
//     final timeFormat = DateFormat('h:mm a');
//     final formattedTime = timeFormat.format(entry.timestamp);
//
//     // Determine color based on mode (red for PRIVATE, blue for PUBLIC)
//     final modeColor = entry.mode == 'PRIVATE' ? Colors.red : Colors.blue;
//     final modeIcon = entry.mode == 'PRIVATE' ? Icons.two_wheeler : Icons.taxi_alert;
//
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: modeColor.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(
//           color: modeColor.withOpacity(0.2),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 32,
//             height: 32,
//             decoration: BoxDecoration(
//               color: modeColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(
//               modeIcon,
//               color: modeColor,
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       formattedTime,
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                         fontWeight: FontWeight.w600,
//                         color: modeColor,
//                       ),
//                     ),
//                     Text(
//                       '${entry.odometer.toStringAsFixed(2)} km',
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       entry.mode,
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                         color: AppTheme.textSecondary,
//                         fontSize: 11,
//                       ),
//                     ),
//                     Text(
//                       _getEventTypeLabel(entry.eventType),
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                         color: AppTheme.textSecondary,
//                         fontSize: 11,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// Get human-readable label for event type
//   String _getEventTypeLabel(String eventType) {
//     switch (eventType) {
//       case 'START':
//         return 'Visit Start';
//       case 'SWITCH_TO_PUBLIC':
//         return 'Switch to Public';
//       case 'SWITCH_TO_PRIVATE':
//         return 'Switch to Private';
//       case 'END':
//         return 'Visit End';
//       default:
//         return eventType;
//     }
//   }
// }
  @override
  Widget build(BuildContext context) {
    final odometerDistance = widget.endOdometer - widget.startOdometer;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isApproved = widget.verificationStatus == 'approved';
    final statusColor = isApproved ? AppTheme.kaziGold : AppTheme.kaziRed;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.kaziBlack),
          onPressed: () => context.go('/dashboard'),
        ),
        title: Text(
          'Final Summary',
          style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            child: Column(
              children: [
                // Hero icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor.withOpacity(0.15),
                  ),
                  child: Icon(Icons.check_circle, color: statusColor, size: 48),
                ),
                const SizedBox(height: 12),
                Text(
                  'Mixed Mode Completed',
                  style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: isApproved ? AppTheme.kaziGold.withOpacity(0.1) : AppTheme.kaziRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    isApproved ? 'VERIFIED' : 'FLAGGED FOR REVIEW',
                    style: AppTypography.labelMedium(context, color: statusColor, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 28),

                // Two‑column metrics
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        label: 'Odometer',
                        value: '${odometerDistance.toStringAsFixed(2)} km',
                        icon: Icons.speed,
                        color: AppTheme.kaziRed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        label: 'GPS Total',
                        value: '${widget.totalDistance.toStringAsFixed(2)} km',
                        icon: Icons.location_on,
                        color: AppTheme.kaziPurple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        label: 'Public Segments',
                        value: widget.publicSegments.toString(),
                        icon: Icons.directions_bus,
                        color: AppTheme.kaziPurple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        label: 'Private Segments',
                        value: widget.privateSegments.toString(),
                        icon: Icons.two_wheeler,
                        color: AppTheme.kaziRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Variance & tolerance card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Variance', style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary)),
                          Text(
                            '${widget.variance?.toStringAsFixed(2) ?? '--'}%',
                            style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: statusColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: (widget.variance?.abs() ?? 0) / 30,
                        backgroundColor: Colors.grey[200],
                        color: statusColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tolerance: ±15%',
                        style: AppTypography.caption(context, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Odometer history (collapsible)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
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
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Odometer History',
                                        style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                                      ),
                                      Text(
                                        '${widget.odometerHistory.length} entries',
                                        style: AppTypography.caption(context, color: AppTheme.textSecondary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Icon(
                                _isOdometerHistoryExpanded ? Icons.expand_less : Icons.expand_more,
                                color: AppTheme.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_isOdometerHistoryExpanded)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: Column(
                            children: widget.odometerHistory.asMap().entries.map((entry) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildAnimatedOdometerEntry(entry.value, entry.key),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Status message for flagged visits
                if (!isApproved)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.kaziRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.kaziRed.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppTheme.kaziRed),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'An exception has been created for this visit due to variance exceeding tolerance. BI team will review.',
                            style: AppTypography.bodySmall(context, color: AppTheme.kaziRed),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          // Floating submit button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -4))],
                ),
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.kaziGold,
                    disabledBackgroundColor: AppTheme.kaziGold.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                      : Text('Submit to BI', style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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

  Widget _buildAnimatedOdometerEntry(OdometerHistoryEntry entry, int index) {
    final modeColor = entry.mode == 'PRIVATE' ? AppTheme.kaziRed : AppTheme.kaziPurple;
    final modeIcon = entry.mode == 'PRIVATE' ? Icons.two_wheeler : Icons.directions_bus;
    return Container(
      padding: const EdgeInsets.all(12),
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
            decoration: BoxDecoration(
              color: modeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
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
    ).animate(delay: Duration(milliseconds: index * 80)).fadeIn(duration: 300.ms).slideY(begin: 0.1);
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
}