import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../models/visit.dart';
import '../../models/visit_segment.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/bill_provider.dart';
import '../../providers/backend_services_provider.dart';
import '../../services/core/notification_service.dart';
import '../../services/backend/bi_submission_service.dart';
import '../../services/backend/visit_payload_builder.dart';
import '../../services/core/local_database_service.dart';
import '../../services/visits/reimbursement_service.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_button.dart';


class PrivateVisitVerificationScreen extends ConsumerStatefulWidget {
  final double startOdometer;
  final double endOdometer;
  final double odometerDistance;
  final double geoDistance;
  final int duration;
  final String imagePath;

  const PrivateVisitVerificationScreen({
    Key? key,
    required this.startOdometer,
    required this.endOdometer,
    required this.odometerDistance,
    required this.geoDistance,
    required this.duration,
    required this.imagePath,
  }) : super(key: key);

  @override
  ConsumerState<PrivateVisitVerificationScreen> createState() =>
      _PrivateVisitVerificationScreenState();
}
//
// class _PrivateVisitVerificationScreenState
//     extends ConsumerState<PrivateVisitVerificationScreen> {
//   late double _variance;
//   late bool _isWithinTolerance;
//   bool _isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _calculateVariance();
//   }
//
//   void _calculateVariance() {
//     // Variance = (Odometer Distance - GEO Distance) / GEO Distance × 100
//     if (widget.geoDistance > 0) {
//       _variance = ((widget.odometerDistance - widget.geoDistance) /
//               widget.geoDistance *
//               100)
//           .abs();
//       _isWithinTolerance = _variance <= 15.0; // ±15% tolerance
//     } else {
//       _variance = 0;
//       _isWithinTolerance = true;
//     }
//   }
//
//   void _handleContinue() async {
//     setState(() => _isLoading = true);
//
//     try {
//       // Import necessary services
//       final appState = ref.read(appStateProvider);
//       final user = appState.user;
//       final deviceId = appState.deviceId ?? 'unknown';
//
//       if (user == null) {
//         throw Exception('User data is missing - please login again');
//       }
//
//       // Get activeVisitId - if it's null, we'll generate one
//       String visitId = appState.activeVisitId ?? const Uuid().v4();
//
//       // Calculate start time from duration
//       final endTime = DateTime.now();
//       final startTime = endTime.subtract(Duration(seconds: widget.duration));
//
//       // Get stored start odometer image
//       final startOdoImage = await ref.read(appStateProvider.notifier).getStoredStartOdometerImage();
//
//       // Create a segment to hold the odometer photos (Requirement for Bill Details)
//       final segment = VisitSegment(
//         id: const Uuid().v4(),
//         segmentType: VisitType.private,
//         startTime: startTime,
//         endTime: endTime,
//         odometerStart: widget.startOdometer,
//         odometerEnd: widget.endOdometer,
//         gpsDistance: widget.geoDistance,
//         odometerDistance: widget.odometerDistance,
//         startOdometerImage: startOdoImage,
//         endOdometerImage: widget.imagePath,
//         isActive: false,
//         isVerified: true,
//       );
//
//       // Create visit object from the parameters we have
//       final reimbursementAmount =
//           ReimbursementService.calculatePrivateVehicleReimbursement(
//         widget.odometerDistance,
//       );
//
//       final visit = Visit(
//         id: visitId,
//         officerId: user.id,
//         visitType: VisitType.private,
//         status: VisitStatus.completed,
//         startTime: startTime,
//         endTime: endTime,
//         totalGpsDistance: widget.geoDistance,
//         totalOdometerDistance: widget.odometerDistance,
//         variancePercentage: _variance,
//         isVarianceAcceptable: _isWithinTolerance,
//         reimbursementAmount: reimbursementAmount,
//         exceptionReason: _isWithinTolerance ? null : 'Variance exceeds tolerance',
//         segments: [segment], // Pass the segment with photos
//       );
//
//       print('📋 [PrivateVisitVerification] Submitting visit:');
//       print('   • Visit ID: $visitId');
//       print('   • Officer ID: ${user.id}');
//       print('   • Start Odo Image: $startOdoImage');
//       print('   • End Odo Image: ${widget.imagePath}');
//
//       await LocalDatabaseService.saveVisit(visit);
//
//       // REAL BACKEND: Submit visit to backend database
//       final visitPersistenceService = ref.read(visitPersistenceServiceProvider);
//       final payloadBuilder = VisitPayloadBuilder();
//
//       // Build visit submission payload with individual parameters
//       final payload = await payloadBuilder.buildPayload(
//         visitId: visit.id,
//         officerId: user.id,
//         startTime: visit.startTime,
//         endTime: visit.endTime ?? DateTime.now(),
//         startOdometer: widget.startOdometer,
//         endOdometer: widget.endOdometer,
//         gpsDistance: widget.geoDistance,
//         photoPaths: [widget.imagePath], // Pass the ending odometer photo
//         deviceId: deviceId,
//         appVersion: '1.0.0', // TODO: Get from package info
//         notes: null,
//         exceptionReason: _isWithinTolerance ? null : 'Variance exceeds tolerance',
//       );
//
//       // Submit to backend
//       final submissionResponse = await visitPersistenceService.submitVisit(
//         payload: payload,
//       );
//
//       print('✅ VISIT SUBMITTED TO BACKEND');
//
//       // Submit to BI system
//       final result = await BISubmissionService.submitVisitToBI(
//         visit: visit,
//         officerId: user.id,
//         deviceId: deviceId,
//         receiptImagePath: widget.imagePath,
//       );
//
//       if (!result.success) {
//         throw Exception(result.message);
//       }
//
//       await ref.read(billBootstrapProvider.future);
//       await ref.read(billProvider.notifier).refresh();
//
//       await ref.read(appStateProvider.notifier).archiveCompletedVisit(visit);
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
//       await Future.delayed(const Duration(milliseconds: 1000));
//
//       if (mounted) {
//         context.go('/dashboard');
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Failed to submit: $e');
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Verification Results'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: AppTheme.textPrimary,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => context.go('/private-visit-end', extra: {
//             'startOdometer': widget.startOdometer,
//             'geoDistance': widget.geoDistance,
//             'duration': widget.duration,
//           }),
//         ),
//       ),
//       backgroundColor: AppTheme.bgLight,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Status Icon with Animation
//               Center(
//                 child: Container(
//                   width: 100,
//                   height: 100,
//                   decoration: BoxDecoration(
//                     color: _isWithinTolerance
//                         ? Colors.green.withOpacity(0.1)
//                         : Colors.orange.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(50),
//                   ),
//                   child: Icon(
//                     _isWithinTolerance
//                         ? Icons.check_circle
//                         : Icons.warning_amber,
//                     color: _isWithinTolerance ? Colors.green : Colors.orange,
//                     size: 56,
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
//                 child: Column(
//                   children: [
//                     Text(
//                       _isWithinTolerance
//                           ? 'Verification Passed'
//                           : 'Variance Detected',
//                       style: AppTypography.headlineSmall(context, weight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       _isWithinTolerance
//                           ? 'Your odometer reading matches GPS distance'
//                           : 'Odometer reading exceeds tolerance band',
//                       style: AppTypography.labelLarge(context, color: Colors.grey[600]),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Status Banner
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       (_isWithinTolerance ? Colors.green : Colors.orange)
//                           .withOpacity(0.1),
//                       (_isWithinTolerance ? Colors.green : Colors.orange)
//                           .withOpacity(0.05),
//                     ],
//                   ),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: (_isWithinTolerance ? Colors.green : Colors.orange)
//                         .withOpacity(0.3),
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 10,
//                       height: 10,
//                       decoration: BoxDecoration(
//                         color: _isWithinTolerance ? Colors.green : Colors.orange,
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Text(
//                         _isWithinTolerance
//                             ? 'Distance verification successful'
//                             : 'Exception created for BI review',
//                         style: AppTypography.labelMedium(context,
//                           color: _isWithinTolerance ? Colors.green : Colors.orange,
//                           weight: FontWeight.w600),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Verification Details Card
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: BorderSide(color: Colors.grey[200]!),
//                 ),
//                 color: Colors.white,
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       _buildDetailRow(
//                         'Odometer Distance',
//                         '${widget.odometerDistance.toStringAsFixed(2)} km',
//                         Icons.speed,
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'GPS Distance',
//                         '${widget.geoDistance.toStringAsFixed(2)} km',
//                         Icons.location_on,
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Variance',
//                         '${_variance.toStringAsFixed(2)}%',
//                         Icons.trending_up,
//                         valueColor: _isWithinTolerance ? Colors.green : Colors.orange,
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Tolerance Band',
//                         '±15%',
//                         Icons.check_box,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Reimbursement Breakdown Card
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: BorderSide(color: Colors.grey[200]!),
//                 ),
//                 color: Colors.white,
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(Icons.account_balance_wallet, size: 20, color: AppTheme.primary),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Reimbursement Breakdown',
//                             style: AppTypography.titleSmall(context, weight: FontWeight.bold),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//                       _buildReimbursementRow(
//                         'Odometer Distance',
//                         '${widget.odometerDistance.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 8),
//                       _buildReimbursementRow(
//                         'Rate',
//                         '৳5.0/km',
//                       ),
//                       const Divider(height: 16),
//                       _buildReimbursementRow(
//                         'Total Reimbursement',
//                         '৳ ${(widget.odometerDistance * 5.0).toStringAsFixed(2)}',
//                         isTotal: true,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Info Box
//               Container(
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: (_isWithinTolerance ? Colors.green : Colors.orange)
//                       .withOpacity(0.05),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: (_isWithinTolerance ? Colors.green : Colors.orange)
//                         .withOpacity(0.2),
//                   ),
//                 ),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Icon(
//                       _isWithinTolerance
//                           ? Icons.check_circle
//                           : Icons.info_outline,
//                       color: _isWithinTolerance ? Colors.green : Colors.orange,
//                       size: 18,
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Text(
//                         _isWithinTolerance
//                             ? 'Your distance reading is accurate and within acceptable variance. You can proceed to summary.'
//                             : 'An exception has been created for manual review by the BI team. You can still proceed to summary.',
//                         style: AppTypography.bodySmall(context,
//                           color: _isWithinTolerance ? Colors.green[900] : Colors.orange[900]),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Continue Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _handleContinue,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primary,
//                     disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     elevation: 0,
//                   ),
//                   child: _isLoading
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(Colors.white),
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Icon(Icons.send, size: 20),
//                             const SizedBox(width: 10),
//                             Text(
//                               'SUBMIT TO BI',
//                               style: AppTypography.titleSmall(context, color: Colors.white, weight: FontWeight.bold),
//                             ),
//                           ],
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
//   Widget _buildReimbursementRow(String label, String value, {bool isTotal = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: AppTypography.bodySmall(context,
//             color: isTotal ? AppTheme.textPrimary : Colors.grey[600],
//             weight: isTotal ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//         Text(
//           value,
//           style: AppTypography.bodySmall(context,
//             weight: FontWeight.bold,
//             color: isTotal ? AppTheme.primary : AppTheme.textPrimary,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildDetailRow(
//     String label,
//     String value,
//     IconData icon, {
//     Color? valueColor,
//   }) {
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
//                 style: AppTypography.titleMedium(context, color: valueColor ?? AppTheme.textPrimary, weight: FontWeight.bold),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

class _PrivateVisitVerificationScreenState
    extends ConsumerState<PrivateVisitVerificationScreen> {
  late double _variance;
  late bool _isWithinTolerance;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _calculateVariance();
  }

  void _calculateVariance() {
    // Variance = (Odometer Distance - GEO Distance) / GEO Distance × 100
    if (widget.geoDistance > 0) {
      _variance = ((widget.odometerDistance - widget.geoDistance) /
          widget.geoDistance *
          100)
          .abs();
      _isWithinTolerance = _variance <= 15.0; // ±15% tolerance
    } else {
      _variance = 0;
      _isWithinTolerance = true;
    }
  }

  void _handleContinue() async {
    setState(() => _isLoading = true);

    try {
      // Import necessary services
      final appState = ref.read(appStateProvider);
      final user = appState.user;
      final deviceId = appState.deviceId ?? 'unknown';

      if (user == null) {
        throw Exception('User data is missing - please login again');
      }

      // Get activeVisitId - if it's null, we'll generate one
      String visitId = appState.activeVisitId ?? const Uuid().v4();

      // Calculate start time from duration
      final endTime = DateTime.now();
      final startTime = endTime.subtract(Duration(seconds: widget.duration));

      // Get stored start odometer image
      final startOdoImage = await ref.read(appStateProvider.notifier).getStoredStartOdometerImage();

      // Create a segment to hold the odometer photos (Requirement for Bill Details)
      final segment = VisitSegment(
        id: const Uuid().v4(),
        segmentType: VisitType.private,
        startTime: startTime,
        endTime: endTime,
        odometerStart: widget.startOdometer,
        odometerEnd: widget.endOdometer,
        gpsDistance: widget.geoDistance,
        odometerDistance: widget.odometerDistance,
        startOdometerImage: startOdoImage,
        endOdometerImage: widget.imagePath,
        isActive: false,
        isVerified: true,
      );

      // Create visit object from the parameters we have
      final reimbursementAmount =
      ReimbursementService.calculatePrivateVehicleReimbursement(
        widget.odometerDistance,
      );

      final visit = Visit(
        id: visitId,
        officerId: user.id,
        visitType: VisitType.private,
        status: VisitStatus.completed,
        startTime: startTime,
        endTime: endTime,
        totalGpsDistance: widget.geoDistance,
        totalOdometerDistance: widget.odometerDistance,
        variancePercentage: _variance,
        isVarianceAcceptable: _isWithinTolerance,
        reimbursementAmount: reimbursementAmount,
        exceptionReason: _isWithinTolerance ? null : 'Variance exceeds tolerance',
        segments: [segment], // Pass the segment with photos
      );

      print('📋 [PrivateVisitVerification] Submitting visit:');
      print('   • Visit ID: $visitId');
      print('   • Officer ID: ${user.id}');
      print('   • Start Odo Image: $startOdoImage');
      print('   • End Odo Image: ${widget.imagePath}');

      await LocalDatabaseService.saveVisit(visit);

      // REAL BACKEND: Submit visit to backend database
      final visitPersistenceService = ref.read(visitPersistenceServiceProvider);
      final payloadBuilder = VisitPayloadBuilder();

      // Build visit submission payload with individual parameters
      final payload = await payloadBuilder.buildPayload(
        visitId: visit.id,
        officerId: user.id,
        startTime: visit.startTime,
        endTime: visit.endTime ?? DateTime.now(),
        startOdometer: widget.startOdometer,
        endOdometer: widget.endOdometer,
        gpsDistance: widget.geoDistance,
        photoPaths: [widget.imagePath], // Pass the ending odometer photo
        deviceId: deviceId,
        appVersion: '1.0.0',
        notes: null,
        exceptionReason: _isWithinTolerance ? null : 'Variance exceeds tolerance',
      );

      // Submit to backend
      await visitPersistenceService.submitVisit(
        payload: payload,
      );

      print('✅ VISIT SUBMITTED TO BACKEND');

      // Submit to BI system
      final result = await BISubmissionService.submitVisitToBI(
        visit: visit,
        officerId: user.id,
        deviceId: deviceId,
        receiptImagePath: widget.imagePath,
      );

      if (!result.success) {
        throw Exception(result.message);
      }

      await ref.read(billBootstrapProvider.future);
      await ref.read(billProvider.notifier).refresh();

      await ref.read(appStateProvider.notifier).archiveCompletedVisit(visit);

      // Show success notification with submission details
      if (mounted) {
        final message = result.hasExceptions!
            ? 'Visit submitted with ${result.exceptionCount} exception(s) for review'
            : 'Visit submitted successfully';

        await NotificationService().showSuccess(message);
      }

      // Wait for state updates to fully propagate through Riverpod
      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed to submit: $e');
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final horizontalPadding = isTablet ? 48.0 : 20.0;

    final statusColor = _isWithinTolerance ? AppTheme.kaziGold : AppTheme.kaziRed;
    final statusBgColor = _isWithinTolerance
        ? AppTheme.kaziGold.withOpacity(0.1)
        : AppTheme.kaziRed.withOpacity(0.1);
    final statusIcon = _isWithinTolerance ? Icons.check_circle : Icons.warning_amber;

    return Scaffold(
      appBar: AppBar(
        title: Text('Verification Results', style: AppTypography.titleMedium(context, weight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.go('/private-visit-end', extra: {
            'startOdometer': widget.startOdometer,
            'geoDistance': widget.geoDistance,
            'duration': widget.duration,
          }),
        ),
      ),
      backgroundColor: AppTheme.bgLight,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Status Icon (brand color) ----------
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 56),
                ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.5, 0.5)),
              ),
              const SizedBox(height: 24),

              // ---------- Title (brand black) ----------
              Center(
                child: Column(
                  children: [
                    Text(
                      _isWithinTolerance ? 'Verification Passed' : 'Variance Detected',
                      style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isWithinTolerance
                          ? 'Your odometer reading matches GPS distance'
                          : 'Odometer reading exceeds tolerance band',
                      style: AppTypography.labelLarge(context, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // ---------- Status Banner (brand color) ----------
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isWithinTolerance
                            ? 'Distance verification successful'
                            : 'Exception created for BI review',
                        style: AppTypography.labelMedium(context, color: statusColor, weight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 24),

              // ---------- Verification Details Card (brand purple accents) ----------
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.grey[200]!, width: 1.5),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _buildAnimatedDetailRow(
                        'Odometer Distance',
                        '${widget.odometerDistance.toStringAsFixed(2)} km',
                        Icons.speed,
                        delay: 0,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildAnimatedDetailRow(
                        'GPS Distance',
                        '${widget.geoDistance.toStringAsFixed(2)} km',
                        Icons.location_on,
                        delay: 100,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildAnimatedDetailRow(
                        'Variance',
                        '${_variance.toStringAsFixed(2)}%',
                        Icons.trending_up,
                        valueColor: statusColor,
                        delay: 200,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildAnimatedDetailRow(
                        'Tolerance Band',
                        '±15%',
                        Icons.check_box,
                        delay: 300,
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 24),

              // ---------- Reimbursement Breakdown Card (brand gold) ----------
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.grey[200]!, width: 1.5),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.account_balance_wallet, size: 20, color: AppTheme.kaziGold),
                          const SizedBox(width: 8),
                          Text(
                            'Reimbursement Breakdown',
                            style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildReimbursementRow(
                        'Odometer Distance',
                        '${widget.odometerDistance.toStringAsFixed(2)} km',
                      ),
                      const SizedBox(height: 8),
                      _buildReimbursementRow('Rate', '৳5.0/km'),
                      const Divider(height: 16),
                      _buildReimbursementRow(
                        'Total Reimbursement',
                        '৳ ${(widget.odometerDistance * 5.0).toStringAsFixed(2)}',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 400.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 24),

              // ---------- Info Box (brand purple) ----------
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withOpacity(0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isWithinTolerance
                            ? 'Your distance reading is accurate and within acceptable variance. You can proceed to summary.'
                            : 'An exception has been created for manual review by the BI team. You can still proceed to summary.',
                        style: AppTypography.bodySmall(context, color: statusColor),
                      ),
                    ),
                  ],
                ),
              ).animate(delay: 500.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 32),

              // ---------- Submit Button (brand red) ----------
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.kaziRed,
                    disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2,
                    ),
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.send, size: 20, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        'SUBMIT TO BI',
                        style: AppTypography.titleSmall(context, color: Colors.white, weight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 600.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Animated version of the detail row
  Widget _buildAnimatedDetailRow(
      String label,
      String value,
      IconData icon, {
        Color? valueColor,
        int delay = 0,
      }) {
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
                style: AppTypography.titleMedium(context, color: valueColor ?? AppTheme.kaziBlack, weight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    ).animate(delay: Duration(milliseconds: delay)).fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildReimbursementRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall(context,
            color: isTotal ? AppTheme.kaziBlack : Colors.grey[600],
            weight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: AppTypography.bodySmall(context,
            weight: FontWeight.bold,
            color: isTotal ? AppTheme.kaziGold : AppTheme.kaziBlack,
          ),
        ),
      ],
    );
  }
}