import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/submission_provider.dart';
import '../../utils/debug_logger.dart';
import '../../widgets/app_ui_components.dart';

enum DateRangeOption {
  last7Days,
  last30Days,
  last90Days,
  custom,
  all,
}

class   SubmissionHistoryScreen extends ConsumerStatefulWidget {
  const SubmissionHistoryScreen({super.key});

  @override
  ConsumerState<SubmissionHistoryScreen> createState() =>
      _SubmissionHistoryScreenState();
}

class _SubmissionHistoryScreenState
    extends ConsumerState<SubmissionHistoryScreen> {

  @override
  void initState() {
    super.initState();
    // Reset pagination when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(submissionPaginationProvider.notifier).reset();
      // Trigger logging by reading the providers
      ref.read(filteredSubmissionProvider);
      ref.read(paginatedSubmissionProvider);
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _handleDateRangeChanged(DateTime? start, DateTime? end) {
    ref.read(submissionFilterStateProvider.notifier).setDateRange(start, end);
    ref.read(submissionPaginationProvider.notifier).reset();
  }

  String _formatDate(String? isoString) {
    if (isoString == null) return '-';
    try {
      final dt = DateTime.parse(isoString);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoString;
    }
  }

  String _getDateRangeLabel(SubmissionFilterState filterState) {
    if (filterState.startDate == null && filterState.endDate == null) {
      return 'All time';
    }
    
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final ninetyDaysAgo = now.subtract(const Duration(days: 90));

    if (filterState.startDate != null && filterState.endDate != null) {
      // Check if it matches preset ranges
      if (_isSameDay(filterState.startDate, sevenDaysAgo) && _isSameDay(filterState.endDate, now)) {
        return 'Last 7 days';
      }
      if (_isSameDay(filterState.startDate, thirtyDaysAgo) && _isSameDay(filterState.endDate, now)) {
        return 'Last 30 days';
      }
      if (_isSameDay(filterState.startDate, ninetyDaysAgo) && _isSameDay(filterState.endDate, now)) {
        return 'Last 90 days';
      }
      return 'Custom range';
    }

    return 'All time';
  }

  bool _isSameDay(DateTime? date1, DateTime? date2) {
    if (date1 == null || date2 == null) return false;
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  bool _isDateRangeSelected(SubmissionFilterState filterState, DateTime? start, DateTime? end) {
    if (start == null && end == null) {
      return filterState.startDate == null && filterState.endDate == null;
    }
    return _isSameDay(filterState.startDate, start) && _isSameDay(filterState.endDate, end);
  }

  String _formatVisitType(String? visitType) {
    if (visitType == null) return 'Unknown';
    if (visitType.toLowerCase().contains('private')) return 'Private';
    if (visitType.toLowerCase().contains('public')) return 'Public';
    if (visitType.toLowerCase().contains('mixed')) return 'Mixed';
    return visitType;
  }

  void _showDateRangeMenu(
    BuildContext context,
    SubmissionFilterState filterState,
  ) {
    showAppOptionsSheet(
      context: context,
      title: 'Date range',
      subtitle: 'Filter submission history',
      options: [
        AppSheetOption(
          label: 'All time',
          icon: Icons.calendar_month_outlined,
          selected: _isDateRangeSelected(filterState, null, null),
          onSelect: () => _handleDateRangeChanged(null, null),
        ),
        AppSheetOption(
          label: 'Last 7 days',
          icon: Icons.date_range_outlined,
          selected: _isDateRangeSelected(
            filterState,
            DateTime.now().subtract(const Duration(days: 7)),
            DateTime.now(),
          ),
          onSelect: () => _handleDateRangeChanged(
            DateTime.now().subtract(const Duration(days: 7)),
            DateTime.now(),
          ),
        ),
        AppSheetOption(
          label: 'Last 30 days',
          icon: Icons.date_range_outlined,
          selected: _isDateRangeSelected(
            filterState,
            DateTime.now().subtract(const Duration(days: 30)),
            DateTime.now(),
          ),
          onSelect: () => _handleDateRangeChanged(
            DateTime.now().subtract(const Duration(days: 30)),
            DateTime.now(),
          ),
        ),
        AppSheetOption(
          label: 'Last 90 days',
          icon: Icons.date_range_outlined,
          selected: _isDateRangeSelected(
            filterState,
            DateTime.now().subtract(const Duration(days: 90)),
            DateTime.now(),
          ),
          onSelect: () => _handleDateRangeChanged(
            DateTime.now().subtract(const Duration(days: 90)),
            DateTime.now(),
          ),
        ),
        AppSheetOption(
          label: 'Custom range',
          subtitle: 'Pick start and end dates',
          icon: Icons.edit_calendar_outlined,
          selected: filterState.startDate != null &&
              filterState.endDate != null &&
              !_isDateRangeSelected(
                filterState,
                DateTime.now().subtract(const Duration(days: 7)),
                DateTime.now(),
              ) &&
              !_isDateRangeSelected(
                filterState,
                DateTime.now().subtract(const Duration(days: 30)),
                DateTime.now(),
              ) &&
              !_isDateRangeSelected(
                filterState,
                DateTime.now().subtract(const Duration(days: 90)),
                DateTime.now(),
              ),
          onSelect: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppTheme.primary,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              _handleDateRangeChanged(picked.start, picked.end);
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final paginatedSubmissions = ref.watch(paginatedSubmissionProvider);
    final filteredSubmissions = ref.watch(filteredSubmissionProvider);
    final filterState = ref.watch(submissionFilterStateProvider);
    final paginationState = ref.watch(submissionPaginationProvider);

    final totalRecords = filteredSubmissions.length;
    final hasMoreRecords = paginationState.hasMoreRecords(totalRecords);

    final totalDistance = paginatedSubmissions.fold<double>(
      0,
      (sum, sub) => sum + ((sub['distance'] as num?)?.toDouble() ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submission History'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              context.go('/dashboard');
            }
          },
        ),
      ),
      backgroundColor: AppTheme.bgLight,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: AppSummaryStatsCard(
              items: [
                AppStatItem(
                  label: 'Submissions',
                  value: totalRecords.toString(),
                  icon: Icons.assignment_outlined,
                ),
                AppStatItem(
                  label: 'Total distance',
                  value: '${totalDistance.toStringAsFixed(2)} km',
                  icon: Icons.route_outlined,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: AppFilterChipButton(
              icon: Icons.calendar_today_outlined,
              label: _getDateRangeLabel(filterState),
              onTap: () => _showDateRangeMenu(context, filterState),
            ),
          ),
          Expanded(
            child: paginatedSubmissions.isEmpty
                ? _buildEmptyState()
                : _buildSubmissionsList(paginatedSubmissions, hasMoreRecords, totalRecords),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const AppEmptyState(
      icon: Icons.history_rounded,
      title: 'No submissions yet',
      message: 'Complete a visit to see your submission history here.',
    );
  }

  Widget _buildSubmissionsList(
    List<Map<String, dynamic>> submissions,
    bool hasMoreRecords,
    int totalRecords,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    final horizontalPadding = isTablet ? 24.0 : 16.0;

    final paginationState = ref.watch(submissionPaginationProvider);
    final isLoading = paginationState.isLoading;

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        final maxExtent = scrollInfo.metrics.maxScrollExtent;
        final currentPixels = scrollInfo.metrics.pixels;

        // Trigger load more when user scrolls near bottom (80% of list)
        if (maxExtent > 0 &&
            currentPixels > maxExtent * 0.8 &&
            hasMoreRecords &&
            !isLoading) {
          ref.read(submissionPaginationProvider.notifier).loadMore(totalRecords);
        }

        return false;
      },
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 16,
        ),
        itemCount: submissions.length + (isLoading ? 1 : (hasMoreRecords ? 0 : (submissions.isNotEmpty ? 1 : 0))),
        itemBuilder: (context, index) {
          // Show submissions
          if (index < submissions.length) {
            final sub = submissions[index];
            return _buildSubmissionCard(sub)
                .animate()
                .fadeIn(duration: 300.ms, delay: (index * 50).ms)
                .slideY(begin: 0.2, end: 0, duration: 300.ms);
          }

          // Show loading indicator only when loading
          if (isLoading) {
            return _buildLoadingIndicator();
          }

          // Show end message only when no more records and not loading
          if (!hasMoreRecords && submissions.isNotEmpty) {
            return _buildEndMessage();
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primary.withOpacity(0.7),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Loading more records...',
              style: AppTypography.bodySmall(
                context,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEndMessage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 48,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 12),
            Text(
              'No more submissions found',
              style: AppTypography.bodyMedium(
                context,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSubmissionCard(Map<String, dynamic> sub) {
    final status = sub['status']?.toString() ?? 'submitted';
    final visitType = _formatVisitType(sub['visitType']?.toString());
    final date = _formatDate(sub['submittedAt']?.toString());
    final distance = (sub['distance'] as num?)?.toDouble() ?? 0.0;
    final hasExceptions = sub['hasExceptions'] == true;
    final submissionId = sub['id']?.toString() ?? '-';

    final statusColor = _getStatusColor(status);
    final modeColor = _getModeColor(visitType);
    final modeIcon = _getModeIcon(visitType);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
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
                        Text(
                          visitType,
                          style: AppTypography.titleSmall(
                            context,
                            weight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          date,
                          style: AppTypography.caption(
                            context,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: AppTypography.labelSmall(
                        context,
                        color: statusColor,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: AppTheme.border),
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildStat(
                      'Distance',
                      '${distance.toStringAsFixed(2)} km',
                      Icons.route_outlined,
                    ),
                  ),
                  Expanded(
                    child: _buildStat(
                      hasExceptions ? 'Exception' : 'Verified',
                      hasExceptions ? 'Review' : 'Passed',
                      hasExceptions
                          ? Icons.warning_amber_rounded
                          : Icons.verified_outlined,
                      color: hasExceptions ? AppTheme.warning : AppTheme.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'ID ${submissionId.length > 24 ? '${submissionId.substring(0, 24)}…' : submissionId}',
                style: AppTypography.caption(
                  context,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: color ?? Colors.grey[500]),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTypography.caption(context, color: Colors.grey[500]),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppTypography.labelMedium(context, color: color ?? AppTheme.textPrimary, weight: FontWeight.w700),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved': return Colors.green;
      case 'submitted': return Colors.blue;
      case 'pending_review': return Colors.orange;
      case 'processing': return Colors.orange;
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  Color _getModeColor(String mode) {
    switch (mode.toLowerCase()) {
      case 'private': return AppTheme.primary;
      case 'public': return Colors.teal;
      case 'mixed': return Colors.purple;
      default: return Colors.grey;
    }
  }

  IconData _getModeIcon(String mode) {
    switch (mode.toLowerCase()) {
      case 'private': return Icons.two_wheeler;
      case 'public': return Icons.directions_bus;
      case 'mixed': return Icons.swap_horiz;
      default: return Icons.directions_car;
    }
  }
}
