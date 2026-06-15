import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';

class SubmissionStatusScreen extends ConsumerStatefulWidget {
  final String submissionId;
  final String status;
  final String? remarks;

  const SubmissionStatusScreen({
    Key? key,
    required this.submissionId,
    required this.status,
    this.remarks,
  }) : super(key: key);

  @override
  ConsumerState<SubmissionStatusScreen> createState() =>
      _SubmissionStatusScreenState();
}

class _SubmissionStatusScreenState extends ConsumerState<SubmissionStatusScreen> {
  late String _currentStatus;
  late DateTime _submittedAt;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.status;
    _submittedAt = DateTime.now();
    _simulateStatusUpdate();
  }

  void _simulateStatusUpdate() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _currentStatus = 'processing';
        });
        NotificationService().showInfo('Submission is being processed');
      }
    });

    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) {
        setState(() {
          _currentStatus = 'approved';
        });
        NotificationService().showSuccess('Submission approved');
      }
    });
  }

  void _handleViewHistory() {
    context.push('/submission-history');
  }

  void _handleBackToDashboard() {
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(_currentStatus);
    final statusIcon = _getStatusIcon(_currentStatus);
    final statusText = _getStatusText(_currentStatus);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submission Status'),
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
              // Status Icon
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 60,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .scale(begin: const Offset(0.5, 0.5)),
              ),
              const SizedBox(height: 24),

              // Status Title
              Center(
                child: Text(
                  statusText,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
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
                        'Status',
                        _currentStatus.toUpperCase(),
                        valueColor: statusColor,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      AppUtils.buildSummaryRow(
                        'Submitted At',
                        _formatDateTime(_submittedAt),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Status Timeline
              _buildStatusTimeline(),
              const SizedBox(height: 24),

              // Remarks (if available)
              if (widget.remarks != null && widget.remarks!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppUtils.info.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppUtils.info.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Remarks',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppUtils.info,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.remarks!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppUtils.info,
                            ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleViewHistory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'View Submission History',
                    style: TextStyle(
                      color: AppUtils.background,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _handleBackToDashboard,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.primary),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Back to Dashboard',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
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

  Widget _buildStatusTimeline() {
    final statuses = ['submitted', 'processing', 'approved'];
    final currentIndex = statuses.indexOf(_currentStatus);

    return Column(
      children: [
        Text(
          'Processing Timeline',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
        ),
        const SizedBox(height: 16),
        ...List.generate(statuses.length, (index) {
          final isCompleted = index <= currentIndex;
          final isCurrent = index == currentIndex;

          return Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppUtils.success.withOpacity(0.1)
                          : AppUtils.textSecondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isCompleted ? AppUtils.success : AppUtils.textSecondary,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.schedule,
                      color: isCompleted ? AppUtils.success : AppUtils.textSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          statuses[index].toUpperCase(),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isCompleted
                                    ? AppUtils.success
                                    : AppTheme.textSecondary,
                              ),
                        ),
                        if (isCurrent)
                          Text(
                            'In progress...',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppUtils.warning,
                                ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (index < statuses.length - 1)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8),
                  child: Container(
                    width: 2,
                    height: 20,
                    color: isCompleted ? AppUtils.success : AppUtils.textSecondary.withOpacity(0.3),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'submitted':
        return AppUtils.info;
      case 'processing':
        return AppUtils.warning;
      case 'approved':
        return AppUtils.success;
      case 'rejected':
        return AppUtils.danger;
      default:
        return AppUtils.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'submitted':
        return Icons.check_circle;
      case 'processing':
        return Icons.hourglass_bottom;
      case 'approved':
        return Icons.verified;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'submitted':
        return 'Submission Received';
      case 'processing':
        return 'Processing...';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Unknown Status';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
