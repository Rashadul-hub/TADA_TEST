import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../providers/app_state_provider.dart';
import '../utils/debug_logger.dart';

/// Filter state for submission history
class SubmissionFilterState {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? visitTypeFilter;
  final String? statusFilter;

  const SubmissionFilterState({
    this.startDate,
    this.endDate,
    this.visitTypeFilter,
    this.statusFilter,
  });

  SubmissionFilterState copyWith({
    DateTime? startDate,
    DateTime? endDate,
    String? visitTypeFilter,
    String? statusFilter,
    bool clearDates = false,
  }) {
    return SubmissionFilterState(
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
      visitTypeFilter: visitTypeFilter ?? this.visitTypeFilter,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }
}

/// Notifier for managing filter state
class SubmissionFilterNotifier extends StateNotifier<SubmissionFilterState> {
  SubmissionFilterNotifier() : super(const SubmissionFilterState());

  void setDateRange(DateTime? start, DateTime? end) {
    if (start == null && end == null) {
      state = state.copyWith(clearDates: true);
    } else {
      state = state.copyWith(startDate: start, endDate: end);
    }
  }

  void setVisitTypeFilter(String? visitType) {
    state = state.copyWith(visitTypeFilter: visitType);
  }

  void setStatusFilter(String? status) {
    state = state.copyWith(statusFilter: status);
  }

  void clearFilters() {
    state = const SubmissionFilterState();
  }
}

/// Provider for filter state
final submissionFilterStateProvider =
    StateNotifierProvider<SubmissionFilterNotifier, SubmissionFilterState>((ref) {
  return SubmissionFilterNotifier();
});

/// Provider for submission history from Hive
final submissionHistoryProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final appState = ref.watch(appStateProvider);
  final officerId = appState.user?.id ?? '';

  try {
    Box<Map> box;
    if (Hive.isBoxOpen('submissions')) {
      box = Hive.box<Map>('submissions');
    } else {
      return [];
    }

    final allSubs = box.values.map((m) => Map<String, dynamic>.from(m)).toList();

    // Filter by officer if we have an ID
    final submissions = officerId.isNotEmpty
        ? allSubs.where((sub) => sub['officerId']?.toString() == officerId).toList()
        : allSubs;

    return submissions;
  } catch (e) {
    return [];
  }
});

/// Filter submissions by date range, visit type and status
List<Map<String, dynamic>> filterSubmissions(
  List<Map<String, dynamic>> submissions,
  DateTime? startDate,
  DateTime? endDate,
  String? visitTypeFilter,
  String? statusFilter,
) {
  var filtered = submissions;

  // Apply date range filter
  if (startDate != null || endDate != null) {
    filtered = filtered.where((sub) {
      final submittedAtStr = sub['submittedAt']?.toString();
      if (submittedAtStr == null) return false;
      
      final submittedAt = DateTime.tryParse(submittedAtStr);
      if (submittedAt == null) return false;

      if (startDate != null && submittedAt.isBefore(startDate)) {
        return false;
      }

      if (endDate != null && submittedAt.isAfter(endDate.add(const Duration(days: 1)))) {
        return false;
      }

      return true;
    }).toList();
  }

  if (visitTypeFilter != null && visitTypeFilter.isNotEmpty) {
    filtered = filtered
        .where((sub) => sub['visitType']?.toString().toLowerCase() == visitTypeFilter.toLowerCase())
        .toList();
  }

  if (statusFilter != null && statusFilter.isNotEmpty) {
    filtered = filtered
        .where((sub) => sub['status']?.toString().toLowerCase() == statusFilter.toLowerCase())
        .toList();
  }

  return filtered;
}

/// Provider for filtered submissions
final filteredSubmissionProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final submissions = ref.watch(submissionHistoryProvider);
  final filterState = ref.watch(submissionFilterStateProvider);

  // Apply filters
  var filtered = filterSubmissions(
    submissions,
    filterState.startDate,
    filterState.endDate,
    filterState.visitTypeFilter,
    filterState.statusFilter,
  );

  // Log submission history data in JSON format
  DebugLogger.logJsonResponse('GET /submissions/history', {
    'totalRecords': filtered.length,
    'filterState': {
      'startDate': filterState.startDate?.toIso8601String(),
      'endDate': filterState.endDate?.toIso8601String(),
      'visitTypeFilter': filterState.visitTypeFilter,
      'statusFilter': filterState.statusFilter,
    },
    'submissionRecords': filtered.map((sub) => {
      'id': sub['id'],
      'visitId': sub['visitId'],
      'visitType': sub['visitType'],
      'status': sub['status'],
      'distance': sub['distance'],
      'submittedAt': sub['submittedAt'],
      'hasExceptions': sub['hasExceptions'],
      'exceptionCount': sub['exceptionCount'],
      'officerId': sub['officerId'],
    }).toList(),
  });

  return filtered;
});

/// Pagination state for load-more style pagination
class PaginationState {
  final int recordsLoaded;    // Total records loaded so far
  final int recordsPerPage;   // Records per load (6)
  final bool isLoading;       // Loading state

  const PaginationState({
    this.recordsLoaded = 6,
    this.recordsPerPage = 6,
    this.isLoading = false,
  });

  PaginationState copyWith({
    int? recordsLoaded,
    int? recordsPerPage,
    bool? isLoading,
  }) {
    return PaginationState(
      recordsLoaded: recordsLoaded ?? this.recordsLoaded,
      recordsPerPage: recordsPerPage ?? this.recordsPerPage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  // Check if there are more records to load
  bool hasMoreRecords(int totalRecords) {
    return recordsLoaded < totalRecords;
  }
}

/// Notifier for load-more pagination
class SubmissionPaginationNotifier extends StateNotifier<PaginationState> {
  SubmissionPaginationNotifier() : super(const PaginationState());

  // Load more records
  void loadMore(int totalRecords) {
    if (state.recordsLoaded < totalRecords && !state.isLoading) {
      state = state.copyWith(isLoading: true);
      
      // Simulate network delay
      Future.delayed(const Duration(milliseconds: 500), () {
        final newCount = state.recordsLoaded + state.recordsPerPage;
        state = state.copyWith(
          recordsLoaded: newCount > totalRecords ? totalRecords : newCount,
          isLoading: false,
        );
      });
    }
  }

  void reset() {
    state = const PaginationState();
  }
}

/// Provider for pagination state
final submissionPaginationProvider =
    StateNotifierProvider<SubmissionPaginationNotifier, PaginationState>((ref) {
  return SubmissionPaginationNotifier();
});

/// Provider for paginated submissions (load-more style)
final paginatedSubmissionProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final filtered = ref.watch(filteredSubmissionProvider);
  final pagination = ref.watch(submissionPaginationProvider);

  // Return only the loaded records
  final displayRecords = pagination.recordsLoaded >= filtered.length
      ? filtered
      : filtered.sublist(0, pagination.recordsLoaded);

  // Log pagination state in JSON format
  DebugLogger.logJsonResponse('GET /submissions/history/paginated', {
    'pagination': {
      'recordsLoaded': pagination.recordsLoaded,
      'recordsPerPage': pagination.recordsPerPage,
      'totalRecords': filtered.length,
      'hasMoreRecords': pagination.hasMoreRecords(filtered.length),
      'isLoading': pagination.isLoading,
      'displayedRecords': displayRecords.length,
    },
    'displayedSubmissions': displayRecords.map((sub) => {
      'id': sub['id'],
      'visitId': sub['visitId'],
      'visitType': sub['visitType'],
      'status': sub['status'],
      'distance': sub['distance'],
      'submittedAt': sub['submittedAt'],
      'hasExceptions': sub['hasExceptions'],
      'exceptionCount': sub['exceptionCount'],
      'officerId': sub['officerId'],
    }).toList(),
  });

  return displayRecords;
});
