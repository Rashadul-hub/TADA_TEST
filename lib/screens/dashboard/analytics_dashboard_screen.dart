import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../services/analytics/analytics_service.dart';
import '../../services/core/local_database_service.dart';
import '../../utils/app_utils.dart';

class AnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<AnalyticsDashboardScreen> createState() =>
      _AnalyticsDashboardScreenState();
}
    
class _AnalyticsDashboardScreenState
    extends ConsumerState<AnalyticsDashboardScreen> {
  late Future<MonthlyReport> _monthlyReportFuture;
  late Future<DistanceVerificationStats> _verificationStatsFuture;
  late Future<ReimbursementSummary> _reimbursementSummaryFuture;
  late Future<Map<String, int>> _dbStatsFuture;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  void _loadAnalytics() {
    final now = DateTime.now();
    _monthlyReportFuture =
        AnalyticsService.generateMonthlyReport(now.year, now.month);
    _verificationStatsFuture =
        AnalyticsService.getDistanceVerificationStats();
    _reimbursementSummaryFuture =
        AnalyticsService.getReimbursementSummary();
    _dbStatsFuture = LocalDatabaseService.getDatabaseStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        elevation: 0,
        backgroundColor: AppUtils.background,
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
              // Monthly Report
              FutureBuilder<MonthlyReport>(
                future: _monthlyReportFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }

                  final report = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Report',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      _buildStatCard(
                        'Total Visits',
                        report.totalVisits.toString(),
                        Icons.location_on,
                        AppTheme.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Completed Visits',
                        report.completedVisits.toString(),
                        Icons.check_circle,
                        AppUtils.success,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Total Distance',
                        '${report.totalDistance.toStringAsFixed(2)} km',
                        Icons.directions_car,
                        AppTheme.secondary,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Total Reimbursement',
                        '\$${report.totalReimbursement.toStringAsFixed(2)}',
                        Icons.attach_money,
                        AppUtils.warning,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Avg Variance',
                        '${report.averageVariance.toStringAsFixed(2)}%',
                        Icons.trending_up,
                        AppUtils.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Exception Cases',
                        report.exceptionCases.toString(),
                        Icons.warning,
                        AppUtils.danger,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Distance Verification Stats
              FutureBuilder<DistanceVerificationStats>(
                future: _verificationStatsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox.shrink();
                  }

                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }

                  final stats = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Distance Verification',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      _buildStatCard(
                        'Total Verifications',
                        stats.totalVerifications.toString(),
                        Icons.verified,
                        AppTheme.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Passed',
                        '${stats.passPercentage.toStringAsFixed(1)}%',
                        Icons.check,
                        AppUtils.success,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Failed',
                        stats.failedVerifications.toString(),
                        Icons.close,
                        AppUtils.danger,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Avg Variance',
                        '${stats.averageVariance.toStringAsFixed(2)}%',
                        Icons.analytics,
                        AppUtils.primary,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Reimbursement Summary
              FutureBuilder<ReimbursementSummary>(
                future: _reimbursementSummaryFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox.shrink();
                  }

                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }

                  final summary = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reimbursement Summary',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      _buildStatCard(
                        'Total Reimbursement',
                        '\$${summary.totalReimbursement.toStringAsFixed(2)}',
                        Icons.attach_money,
                        AppUtils.success,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Approved',
                        '\$${summary.approvedReimbursement.toStringAsFixed(2)}',
                        Icons.check_circle,
                        AppUtils.success,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Pending',
                        '\$${summary.pendingReimbursement.toStringAsFixed(2)}',
                        Icons.schedule,
                        AppUtils.warning,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Database Statistics
              FutureBuilder<Map<String, int>>(
                future: _dbStatsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox.shrink();
                  }

                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }

                  final stats = snapshot.data ?? {};
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Local Database',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      _buildStatCard(
                        'Stored Visits',
                        (stats['visits'] ?? 0).toString(),
                        Icons.folder,
                        AppTheme.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Stored Attendance',
                        (stats['attendance'] ?? 0).toString(),
                        Icons.calendar_today,
                        AppTheme.secondary,
                      ),
                      const SizedBox(height: 12),
                      _buildStatCard(
                        'Stored Locations',
                        (stats['locations'] ?? 0).toString(),
                        Icons.location_on,
                        AppUtils.primary,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Refresh Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _loadAnalytics();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Analytics refreshed'),
                        backgroundColor: AppUtils.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Refresh Analytics',
                    style: TextStyle(
                      color: AppUtils.background,
                      fontWeight: FontWeight.bold,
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

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppUtils.bodySmall(color: AppTheme.textSecondary).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: AppUtils.titleMedium(color: color).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideX(begin: 0.2, end: 0);
  }
}
