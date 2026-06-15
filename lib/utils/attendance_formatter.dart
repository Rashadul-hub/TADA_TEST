import 'package:intl/intl.dart';

/// Utility functions for formatting attendance-related data
class AttendanceFormatter {
  AttendanceFormatter._();

  /// Format date as "MMM dd, yyyy" (e.g., "Jan 15, 2024")
  static String formatAttendanceDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Format time as "hh:mm a" (e.g., "09:00 AM")
  static String formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }

  /// Format work duration as "Xh Ym" (e.g., "8h 30m")
  /// Returns "-- --" if punchOut is null
  static String formatWorkDuration(DateTime punchIn, DateTime? punchOut) {
    if (punchOut == null) {
      return '-- --';
    }

    final duration = punchOut.difference(punchIn);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    return '${hours}h ${minutes}m';
  }

  /// Calculate and format work duration from Duration object
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  /// Format history ID as "ID: [id]"
  static String formatHistoryId(String id) {
    return 'ID: $id';
  }

  /// Format officer ID as "Officer: [officerId]"
  static String formatOfficerId(String officerId) {
    return 'Officer: $officerId';
  }

  /// Format organization name as "Org: [branch]" or "Org: Not specified"
  static String formatOrganization(String? branch) {
    return branch != null && branch.isNotEmpty
        ? 'Org: $branch'
        : 'Org: Not specified';
  }
}
