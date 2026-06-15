import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';

import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../models/visit.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/bill_provider.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../providers/backend_services_provider.dart';
import '../../services/backend/visit_payload_builder.dart';
import '../../services/core/notification_service.dart';
import '../../services/backend/bi_submission_service.dart';
import '../../services/core/local_database_service.dart';
import '../../services/visits/reimbursement_service.dart';
import '../../services/bill_validator.dart';
import '../../models/backend/visit_submission_models.dart';
import '../../utils/time_formatter.dart';
import '../../widgets/reimbursement_breakdown_card.dart';


class PrivateVisitSummaryScreen extends ConsumerStatefulWidget {
  final double startOdometer;
  final double endOdometer;
  final double odometerDistance;
  final double geoDistance;
  final double variance;
  final bool isWithinTolerance;
  final int duration;
  final String imagePath;

  const PrivateVisitSummaryScreen({
    Key? key,
    required this.startOdometer,
    required this.endOdometer,
    required this.odometerDistance,
    required this.geoDistance,
    required this.variance,
    required this.isWithinTolerance,
    required this.duration,
    required this.imagePath,
  }) : super(key: key);

  @override
  ConsumerState<PrivateVisitSummaryScreen> createState() =>
      _PrivateVisitSummaryScreenState();
}

class _PrivateVisitSummaryScreenState
    extends ConsumerState<PrivateVisitSummaryScreen> {
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleSubmit() async {
    setState(() => _isSubmitting = true);

    try {
      // Get app state for user and device info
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
        variancePercentage: BillValidator.calculateVariancePercent(
          widget.odometerDistance,
          widget.geoDistance,
        ),
        isVarianceAcceptable: widget.isWithinTolerance,
        reimbursementAmount: reimbursementAmount,
        exceptionReason: widget.isWithinTolerance ? null : 'Variance exceeds tolerance',
      );

      print('📋 [PrivateVisitSummary] Submitting visit:');
      print('   • Visit ID: $visitId');
      print('   • Officer ID: ${user.id}');
      print('   • Start Time: $startTime');
      print('   • End Time: $endTime');
      print('   • GPS Distance: ${widget.geoDistance} km');
      print('   • Odometer Distance: ${widget.odometerDistance} km');
      print('   • Duration: ${widget.duration} seconds');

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
        appVersion: '1.0.0', // TODO: Get from package info
        notes: null,
        exceptionReason: widget.isWithinTolerance ? null : 'Variance exceeds tolerance',
      );

      // Submit to backend
      final submissionResponse = await visitPersistenceService.submitVisit(
        payload: payload,
      );

      print('✅ VISIT SUBMITTED TO BACKEND');
      print('─────────────────────────────────────────────────────────────');
      print('🆔 VISIT ID: ${submissionResponse.visitId}');
      print('📝 SUBMISSION ID: ${submissionResponse.submissionId}');
      print('🕐 SERVER TIMESTAMP: ${submissionResponse.serverTimestamp}');
      print('═══════════════════════════════════════════════════════════════\n');

      // Submit to BI system
      final result = await BISubmissionService.submitVisitToBI(
        visit: visit,
        officerId: user.id,
        deviceId: deviceId,
      );

      if (!result.success) {
        throw Exception(result.message);
      }

      await ref.read(billProvider.notifier).refresh();

      // Clear location tracking FIRST
      ref.read(visitRouteTrackerProvider.notifier).clear();

      // End visit in app state - this clears activeVisitId, currentVisit, currentVisitType
      ref.read(appStateProvider.notifier).endVisit(
            null,
            totalGpsKm: widget.geoDistance,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Summary'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      backgroundColor: AppTheme.bgLight,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Success Icon with Animation
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 56,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 500.ms)
                        .scale(begin: const Offset(0.5, 0.5)),
                  ),
                  const SizedBox(height: 24),

                  // Title
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Visit Completed',
                          style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ready to submit to BI for verification',
                          style: AppTypography.bodyMedium(context, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Status Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.green.withOpacity(0.1),
                          Colors.green.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.isWithinTolerance
                                ? 'All verifications passed'
                                : 'Exception created for review',
                            style: AppTypography.bodySmall(context, color: Colors.green, weight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Details Card
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey[200]!),
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            'Mode',
                            'Private / Motorbike',
                            Icons.two_wheeler,
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Odometer Distance',
                            '${widget.odometerDistance.toStringAsFixed(2)} km',
                            Icons.speed,
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'GPS Distance',
                            '${widget.geoDistance.toStringAsFixed(2)} km',
                            Icons.location_on,
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Variance',
                            '${widget.variance.toStringAsFixed(2)}%',
                            Icons.trending_up,
                            valueColor: widget.isWithinTolerance
                                ? Colors.green
                                : Colors.orange,
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Duration',
                            formatDuration(widget.duration),
                            Icons.timer,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reimbursement Breakdown Card
                  ReimbursementBreakdownCard(
                    rows: [
                      ReimbursementRow(
                        label: 'Odometer Distance',
                        value: '${widget.odometerDistance.toStringAsFixed(2)} km',
                      ),
                      const ReimbursementRow(
                        label: 'Rate',
                        value: '৳5.0/km',
                      ),
                    ],
                    totalAmount: widget.odometerDistance * 5.0,
                  ),
                  const SizedBox(height: 24),

                  // Status Box
                  if (!widget.isWithinTolerance)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange[700],
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'An exception has been created for this visit due to variance exceeding tolerance. The BI team will review and approve.',
                              style: AppTypography.labelMedium(context, color: Colors.orange[900], weight: FontWeight.w500).copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 100), // Space for bottom button

                ],
              ),
            ),
          ),

          // Floating Submit Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    disabledBackgroundColor: Colors.green.withOpacity(0.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.send, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'SUBMIT TO BI',
                              style: AppTypography.bodyLarge(context, color: Colors.white, weight: FontWeight.bold).copyWith(letterSpacing: 0.5),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelMedium(context, color: Colors.grey[600], weight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppTypography.bodyLarge(context, weight: FontWeight.bold, color: valueColor ?? AppTheme.textPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }

}
