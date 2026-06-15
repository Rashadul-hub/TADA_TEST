import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance.dart';
import '../providers/app_state_provider.dart';
import '../screens/attendance/history/widgets/filter_bar.dart';
import '../utils/debug_logger.dart';

/// Filter state for attendance history
class FilterState {
  final DateTime? startDate;
  final DateTime? endDate;
  final SortOption sortOption;

  const FilterState({
    this.startDate,
    this.endDate,
    this.sortOption = SortOption.dateNewest,
  });

  FilterState copyWith({
    DateTime? startDate,
    DateTime? endDate,
    SortOption? sortOption,
    bool clearDates = false,
  }) {
    return FilterState(
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

/// Notifier for managing filter state
class FilterNotifier extends StateNotifier<FilterState> {
  FilterNotifier() : super(const FilterState());

  void setDateRange(DateTime? start, DateTime? end) {
    if (start == null && end == null) {
      state = state.copyWith(clearDates: true);
    } else {
      state = state.copyWith(startDate: start, endDate: end);
    }
  }

  void setSortOption(SortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void clearFilters() {
    state = const FilterState();
  }
}

/// Provider for filter state
final filterStateProvider =
    StateNotifierProvider<FilterNotifier, FilterState>((ref) {
  return FilterNotifier();
});

/// Provider for attendance history from AppState
final attendanceHistoryProvider = Provider<List<Attendance>>((ref) {
  final appState = ref.watch(appStateProvider);
  return appState.attendanceHistory;
});

/// Filter attendance records by date range
List<Attendance> filterByDateRange(
  List<Attendance> attendance,
  DateTime? start,
  DateTime? end,
) {
  if (start == null && end == null) {
    return attendance;
  }

  return attendance.where((record) {
    final recordDate = record.date;

    if (start != null && recordDate.isBefore(start)) {
      return false;
    }

    if (end != null && recordDate.isAfter(end.add(const Duration(days: 1)))) {
      return false;
    }

    return true;
  }).toList();
}

/// Sort attendance records based on sort option
List<Attendance> sortAttendance(
  List<Attendance> attendance,
  SortOption sortOption,
) {
  final sorted = List<Attendance>.from(attendance);

  switch (sortOption) {
    case SortOption.dateNewest:
      sorted.sort((a, b) => b.date.compareTo(a.date));
      break;
    case SortOption.dateOldest:
      sorted.sort((a, b) => a.date.compareTo(b.date));
      break;
    case SortOption.officerId:
      sorted.sort((a, b) => a.officerId.compareTo(b.officerId));
      break;
    case SortOption.duration:
      sorted.sort((a, b) {
        final durationA = a.workDuration.inMinutes;
        final durationB = b.workDuration.inMinutes;
        return durationB.compareTo(durationA); // Longest first
      });
      break;
  }

  return sorted;
}

/// Provider for filtered and sorted attendance
final filteredAttendanceProvider = Provider<List<Attendance>>((ref) {
  final attendance = ref.watch(attendanceHistoryProvider);
  final filterState = ref.watch(filterStateProvider);

  // Apply date range filter
  var filtered = filterByDateRange(
    attendance,
    filterState.startDate,
    filterState.endDate,
  );

  // Apply sorting
  filtered = sortAttendance(filtered, filterState.sortOption);

  // Log attendance history data in JSON format
  DebugLogger.logJsonResponse('GET /attendance/history', {
    'totalRecords': filtered.length,
    'filterState': {
      'startDate': filterState.startDate?.toIso8601String(),
      'endDate': filterState.endDate?.toIso8601String(),
      'sortOption': filterState.sortOption.toString(),
    },
    'attendanceRecords': filtered.map((record) => {
      'id': record.id,
      'date': record.date.toIso8601String(),
      'punchInTime': record.punchInTime.toIso8601String(),
      'punchOutTime': record.punchOutTime?.toIso8601String(),
      'workDuration': {
        'inMinutes': record.workDuration.inMinutes,
        'inHours': record.workDuration.inHours,
      },
      'punchInLocation': record.punchInLocation != null ? {
        'latitude': record.punchInLocation!.latitude,
        'longitude': record.punchInLocation!.longitude,
      } : null,
      'punchOutLocation': record.punchOutLocation != null ? {
        'latitude': record.punchOutLocation!.latitude,
        'longitude': record.punchOutLocation!.longitude,
      } : null,
      'punchInPhotoPath': record.punchInPhotoPath,
      'punchOutPhotoPath': record.punchOutPhotoPath,
      'status': record.status,
      'notes': record.notes,
      'officerId': record.officerId,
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
class PaginationNotifier extends StateNotifier<PaginationState> {
  PaginationNotifier() : super(const PaginationState());

  // Load more records
  void loadMore(int totalRecords) {
    if (state.recordsLoaded < totalRecords && !state.isLoading) {
      state = state.copyWith(isLoading: true);
      
      // Simulate network delay
      Future.delayed(const Duration(milliseconds: 800), () {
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
final paginationProvider =
    StateNotifierProvider<PaginationNotifier, PaginationState>((ref) {
  return PaginationNotifier();
});

/// Provider for paginated attendance records (load-more style)
final paginatedAttendanceProvider = Provider<List<Attendance>>((ref) {
  final filtered = ref.watch(filteredAttendanceProvider);
  final pagination = ref.watch(paginationProvider);

  // Return only the loaded records
  final displayRecords = pagination.recordsLoaded >= filtered.length
      ? filtered
      : filtered.sublist(0, pagination.recordsLoaded);

  // Log pagination state in JSON format
  DebugLogger.logJsonResponse('GET /attendance/history/paginated', {
    'pagination': {
      'recordsLoaded': pagination.recordsLoaded,
      'recordsPerPage': pagination.recordsPerPage,
      'totalRecords': filtered.length,
      'hasMoreRecords': pagination.hasMoreRecords(filtered.length),
      'isLoading': pagination.isLoading,
      'displayedRecords': displayRecords.length,
    },
    'displayedAttendance': displayRecords.map((record) => {
      'id': record.id,
      'date': record.date.toIso8601String(),
      'punchInTime': record.punchInTime.toIso8601String(),
      'punchOutTime': record.punchOutTime?.toIso8601String(),
      'workDuration': {
        'inMinutes': record.workDuration.inMinutes,
        'inHours': record.workDuration.inHours,
      },
      'punchInLocation': record.punchInLocation != null ? {
        'latitude': record.punchInLocation!.latitude,
        'longitude': record.punchInLocation!.longitude,
      } : null,
      'punchOutLocation': record.punchOutLocation != null ? {
        'latitude': record.punchOutLocation!.latitude,
        'longitude': record.punchOutLocation!.longitude,
      } : null,
      'punchInPhotoPath': record.punchInPhotoPath,
      'punchOutPhotoPath': record.punchOutPhotoPath,
      'status': record.status,
      'notes': record.notes,
      'officerId': record.officerId,
    }).toList(),
  });

  return displayRecords;
});
