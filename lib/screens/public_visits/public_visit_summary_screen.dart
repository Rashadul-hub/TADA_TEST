import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../models/visit.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/bill_provider.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../services/core/notification_service.dart';
import '../../services/backend/bi_submission_service.dart';
import '../../widgets/reimbursement_breakdown_card.dart';

class PublicVisitSummaryScreen extends ConsumerStatefulWidget {
  final double distance;
  final int duration;
  final double cost;
  final String? receiptPath;

  const PublicVisitSummaryScreen({
    Key? key,
    required this.distance,
    required this.duration,
    required this.cost,
    this.receiptPath,
  }) : super(key: key);

  @override
  ConsumerState<PublicVisitSummaryScreen> createState() =>
      _PublicVisitSummaryScreenState();
}

class _PublicVisitSummaryScreenState
    extends ConsumerState<PublicVisitSummaryScreen> {
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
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

      // If visit doesn't have endTime, set it now
      if (currentVisit.endTime == null) {
        currentVisit = currentVisit.copyWith(
          endTime: DateTime.now(),
          status: VisitStatus.completed,
          totalGpsDistance: widget.distance,
          totalPublicTransportCost: widget.cost,
        );
      }

      // Submit to BI system
      final result = await BISubmissionService.submitVisitToBI(
        visit: currentVisit,
        officerId: user.id,
        deviceId: appState.deviceId ?? 'unknown',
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
            totalGpsKm: widget.distance,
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
        // Using replace to prevent back navigation to summary screen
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Success Icon
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 48,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .scale(begin: const Offset(0.5, 0.5)),
              ),
              const SizedBox(height: 24),

              // Title
              Center(
                child: Text(
                  'Visit Completed',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 32),

              // Details Card
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppTheme.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        'Mode',
                        'Public / Other',
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        'Distance',
                        '${widget.distance.toStringAsFixed(2)} km',
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        'Duration',
                        _formatDuration(widget.duration),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        'Travel Cost',
                        '৳(BDT)${widget.cost.toStringAsFixed(2)}',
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
                    label: 'Travel Cost',
                    value: '৳${widget.cost.toStringAsFixed(2)}',
                  ),
                  const ReimbursementRow(
                    label: 'Reimbursement Rate',
                    value: '100%',
                  ),
                ],
                totalAmount: widget.cost,
              ),
              const SizedBox(height: 24),

              // Receipt Section
              if (widget.receiptPath != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Receipt',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(widget.receiptPath!),
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),

              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    disabledBackgroundColor: Colors.green.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
                      : Text(
                          'Submit to BI',
                          style: AppTypography.bodyLarge(context, 
                            color: Colors.white,
                            weight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return '${hours}h ${minutes}m';
  }
}
