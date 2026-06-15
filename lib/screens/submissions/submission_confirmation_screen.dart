import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_button.dart';

class SubmissionConfirmationScreen extends ConsumerStatefulWidget {
  final String submissionId;
  final double totalAmount;
  final int totalDistance;
  final String mode;
  final List<String> exceptionIds;

  const SubmissionConfirmationScreen({
    Key? key,
    required this.submissionId,
    required this.totalAmount,
    required this.totalDistance,
    required this.mode,
    required this.exceptionIds,
  }) : super(key: key);

  @override
  ConsumerState<SubmissionConfirmationScreen> createState() =>
      _SubmissionConfirmationScreenState();
}

class _SubmissionConfirmationScreenState
    extends ConsumerState<SubmissionConfirmationScreen> {
  final _remarksController = TextEditingController();
  bool _isConfirming = false;

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  void _handleConfirm() async {
    setState(() => _isConfirming = true);

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        await NotificationService().showSuccess(
          'Submission confirmed successfully',
        );

        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          context.push(
            '/submission-status',
            extra: {
              'submissionId': widget.submissionId,
              'status': 'submitted',
              'remarks': _remarksController.text,
            },
          );
        }
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed to confirm: $e');
        setState(() => _isConfirming = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Submission'),
        elevation: 0,
        backgroundColor: AppUtils.background,
        leading: AppUtils.buildBackButton(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Icon
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppUtils.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(
                    Icons.done_all,
                    color: AppUtils.success,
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
                  'Confirm Submission',
                  style: AppUtils.headlineSmall().copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Center(
                child: Text(
                  'Review and confirm your submission details',
                  style: AppUtils.bodySmall(color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),

              // Submission Details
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
                      AppUtils.buildSummaryRow(
                        'Submission ID',
                        widget.submissionId,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      AppUtils.buildSummaryRow(
                        'Mode',
                        widget.mode.toUpperCase(),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      AppUtils.buildSummaryRow(
                        'Distance',
                        '${widget.totalDistance} km',
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      AppUtils.buildSummaryRow(
                        'Total Amount',
                        '৳(BDT)${widget.totalAmount.toStringAsFixed(2)}',
                        valueColor: AppUtils.success,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Exceptions Info
              if (widget.exceptionIds.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppUtils.warning.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppUtils.warning.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber,
                        color: AppUtils.warning,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Exceptions Attached',
                              style: AppUtils.bodyMedium(color: AppUtils.warning.withOpacity(0.9)).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.exceptionIds.length} exception(s) will be reviewed by BI team',
                              style: AppUtils.bodySmall(color: AppUtils.warning.withOpacity(0.9)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Remarks Input
              Text(
                'Additional Remarks (Optional)',
                style: AppUtils.bodyMedium(color: AppTheme.textPrimary).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _remarksController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Add any additional remarks or notes',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Confirm Button
              AppButton(
                label: 'Confirm & Submit',
                onPressed: _isConfirming ? null : _handleConfirm,
                isLoading: _isConfirming,
                backgroundColor: AppUtils.success,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
