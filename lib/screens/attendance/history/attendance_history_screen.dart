import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../../config/typography.dart';
import '../../../models/attendance.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/app_state_provider.dart';
import 'widgets/attendance_history_card.dart';
import 'widgets/attendance_detail_modal.dart';
import 'widgets/filter_bar.dart';
import '../../../widgets/app_ui_components.dart';

/// Main screen for displaying attendance history
class AttendanceHistoryScreen extends ConsumerStatefulWidget {
  const AttendanceHistoryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState
    extends ConsumerState<AttendanceHistoryScreen> {
  final bool _isLoading = false;
  DateRangeOption _currentDateRange = DateRangeOption.all;

  @override
  void initState() {
    super.initState();
    // Reset pagination when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paginationProvider.notifier).reset();
      // Trigger logging by reading the providers
      ref.read(filteredAttendanceProvider);
      ref.read(paginatedAttendanceProvider);
    });
  }

  @override
  void dispose() {
    // Clear image cache to free memory
    imageCache.clear();
    imageCache.clearLiveImages();
    super.dispose();
  }

  void _handleDateRangeChanged(DateTime? start, DateTime? end) {
    ref.read(filterStateProvider.notifier).setDateRange(start, end);
    ref.read(paginationProvider.notifier).reset();

    // Update current date range for UI
    setState(() {
      if (start == null && end == null) {
        _currentDateRange = DateRangeOption.all;
      } else if (start != null && end != null) {
        final diff = end.difference(start).inDays;
        if (diff <= 7) {
          _currentDateRange = DateRangeOption.last7Days;
        } else if (diff <= 30) {
          _currentDateRange = DateRangeOption.last30Days;
        } else if (diff <= 90) {
          _currentDateRange = DateRangeOption.last90Days;
        } else {
          _currentDateRange = DateRangeOption.custom;
        }
      }
    });
  }

  void _handleSortChanged(SortOption option) {
    ref.read(filterStateProvider.notifier).setSortOption(option);
  }

  void _handlePhotoTap(String photoPath) {
    // Photo viewer is handled within the detail modal
  }

  void _handleCardTap(Attendance attendance) {
    final organizationName = ref.read(appStateProvider).user?.branch;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AttendanceDetailModal(
        attendance: attendance,
        organizationName: organizationName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final paginatedAttendance = ref.watch(paginatedAttendanceProvider);
    final filteredAttendance = ref.watch(filteredAttendanceProvider);
    final filterState = ref.watch(filterStateProvider);
    final paginationState = ref.watch(paginationProvider);

    final organizationName = appState.user?.branch;
    final totalRecords = filteredAttendance.length;
    final hasMoreRecords = paginationState.hasMoreRecords(totalRecords);

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Attendance History',
          style: AppTypography.titleLarge(context),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: Column(
        children: [
          // Filter bar
          FilterBar(
            onDateRangeChanged: _handleDateRangeChanged,
            onSortChanged: _handleSortChanged,
            currentSort: filterState.sortOption,
            currentDateRange: _currentDateRange,
          ),

          // Content
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : paginatedAttendance.isEmpty
                    ? _buildEmptyState()
                    : _buildAttendanceList(
                        paginatedAttendance,
                        organizationName,
                        hasMoreRecords,
                        totalRecords,
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildEmptyState() {
    return AppEmptyState(
      icon: Icons.event_available_outlined,
      title: 'No attendance records found',
      message: 'Complete your attendance to see records here.',
      actionLabel: 'Return to Dashboard',
      onAction: () => context.go('/dashboard'),
    );
  }

  Widget _buildAttendanceList(
    List attendance,
    String? organizationName,
    bool hasMoreRecords,
    int totalRecords,
  ) {
    // Get screen width for responsive layout
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    
    // Adjust padding based on screen size
    final horizontalPadding = isTablet ? 24.0 : 16.0;
    
    final paginationState = ref.watch(paginationProvider);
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
          ref.read(paginationProvider.notifier).loadMore(totalRecords);
        }
        
        return false;
      },
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 16,
        ),
        itemCount: attendance.length + (isLoading ? 1 : (hasMoreRecords ? 0 : (attendance.isNotEmpty ? 1 : 0))),
        itemBuilder: (context, index) {
          // Show records
          if (index < attendance.length) {
            final record = attendance[index];
            return RepaintBoundary(
              child: AttendanceHistoryCard(
                attendance: record,
                organizationName: organizationName,
                onTap: () => _handleCardTap(record),
                onPhotoTap: _handlePhotoTap,
              )
                  .animate()
                  .fadeIn(duration: 300.ms, delay: (index * 50).ms)
                  .slideY(begin: 0.2, end: 0, duration: 300.ms),
            );
          }
          
          // Show loading indicator only when loading
          if (isLoading) {
            return _buildLoadingIndicator();
          }
          
          // Show end message only when no more records and not loading
          if (!hasMoreRecords && attendance.isNotEmpty) {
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
              'No more History data found',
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

}
