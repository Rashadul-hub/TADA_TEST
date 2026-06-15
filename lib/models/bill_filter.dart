import 'package:flutter/material.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/models/app_state.dart';
import 'bill_status.dart';

/// Officer-facing status groups for bill history filters.
enum BillStatusFilterGroup {
  pending(
    label: 'Pending',
    hint: 'Submitted & awaiting review',
    icon: Icons.hourglass_top_rounded,
    color: AppTheme.warning,
    statuses: [BillStatus.submitted, BillStatus.pendingReview],
  ),
  approved(
    label: 'Approved',
    hint: 'Approved, payment processing',
    icon: Icons.verified_outlined,
    color: AppTheme.success,
    statuses: [BillStatus.approved],
  ),
  paid(
    label: 'Paid',
    hint: 'Reimbursement completed',
    icon: Icons.payments_outlined,
    color: AppTheme.primary,
    statuses: [BillStatus.paid],
  ),
  rejected(
    label: 'Rejected',
    hint: 'Bill was rejected',
    icon: Icons.cancel_outlined,
    color: AppTheme.danger,
    statuses: [BillStatus.rejected],
  );

  const BillStatusFilterGroup({
    required this.label,
    required this.hint,
    required this.icon,
    required this.color,
    required this.statuses,
  });

  final String label;
  final String hint;
  final IconData icon;
  final Color color;
  final List<BillStatus> statuses;

  bool matchesEffectiveStatus(BillStatus effective) =>
      statuses.contains(effective);
}

/// Represents filter criteria for bill history
class BillFilter {
  /// Date range filter
  final DateRange? dateRange;

  /// Grouped status filter (officer-facing)
  final BillStatusFilterGroup? statusGroup;

  /// Visit type filter
  final VisitType? visitType;

  /// Search query for bill ID or visit ID
  final String? searchQuery;

  BillFilter({
    this.dateRange,
    this.statusGroup,
    this.visitType,
    this.searchQuery,
  });

  /// Create a copy with updated fields.
  ///
  /// Use [clearDateRange], [clearStatusGroup], [clearVisitType], or
  /// [clearSearchQuery] to explicitly remove a filter.
  BillFilter copyWith({
    DateRange? dateRange,
    BillStatusFilterGroup? statusGroup,
    VisitType? visitType,
    String? searchQuery,
    bool clearDateRange = false,
    bool clearStatusGroup = false,
    bool clearVisitType = false,
    bool clearSearchQuery = false,
  }) {
    return BillFilter(
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
      statusGroup:
          clearStatusGroup ? null : (statusGroup ?? this.statusGroup),
      visitType: clearVisitType ? null : (visitType ?? this.visitType),
      searchQuery: clearSearchQuery
          ? null
          : (searchQuery ?? this.searchQuery),
    );
  }

  /// Check if any filters are active
  bool get hasActiveFilters =>
      dateRange != null ||
      statusGroup != null ||
      visitType != null ||
      (searchQuery != null && searchQuery!.isNotEmpty);

  /// Clear all filters
  BillFilter clear() {
    return BillFilter();
  }
}

/// Represents a date range for filtering
class DateRange {
  /// Start date of the range
  final DateTime startDate;
  
  /// End date of the range
  final DateTime endDate;

  DateRange({
    required this.startDate,
    required this.endDate,
  });

  /// Create a date range for the last 7 days
  static DateRange last7Days() {
    final now = DateTime.now();
    return DateRange(
      startDate: now.subtract(const Duration(days: 7)),
      endDate: now,
    );
  }

  /// Create a date range for the last 30 days
  static DateRange last30Days() {
    final now = DateTime.now();
    return DateRange(
      startDate: now.subtract(const Duration(days: 30)),
      endDate: now,
    );
  }

  /// Create a date range for the last 90 days
  static DateRange last90Days() {
    final now = DateTime.now();
    return DateRange(
      startDate: now.subtract(const Duration(days: 90)),
      endDate: now,
    );
  }

  static DateRange last1Month() => monthsBack(1);

  static DateRange last2Months() => monthsBack(2);

  static DateRange last6Months() => monthsBack(6);

  static DateRange last1Year() => yearsBack(1);

  static DateRange last2Years() => yearsBack(2);

  static DateRange monthsBack(int months) {
    final end = DateTime.now();
    var year = end.year;
    var month = end.month - months;
    while (month < 1) {
      month += 12;
      year -= 1;
    }
    return DateRange(
      startDate: DateTime(year, month, end.day),
      endDate: end,
    );
  }

  static DateRange yearsBack(int years) {
    final end = DateTime.now();
    return DateRange(
      startDate: DateTime(end.year - years, end.month, end.day),
      endDate: end,
    );
  }

  bool isSameRangeAs(DateRange other) {
    return _isSameCalendarDay(startDate, other.startDate) &&
        _isSameCalendarDay(endDate, other.endDate);
  }

  static bool rangesEqual(DateRange? a, DateRange b) {
    if (a == null) return false;
    return a.isSameRangeAs(b);
  }

  static bool _isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Human-readable label when this range matches a preset.
  String? get presetLabel {
    final presets = <(String, DateRange Function())>[
      ('Last 7 Days', DateRange.last7Days),
      ('Last 1 Month', DateRange.last1Month),
      ('Last 2 Months', DateRange.last2Months),
      ('Last 6 Months', DateRange.last6Months),
      ('Last 1 Year', DateRange.last1Year),
      ('Last 2 Years', DateRange.last2Years),
    ];
    for (final preset in presets) {
      if (isSameRangeAs(preset.$2())) return preset.$1;
    }
    return null;
  }
}
