import '../../models/visit.dart';
import '../core/local_database_service.dart';
import '../location/location_service.dart';
class AnalyticsService {
  /// Generate trip report for a visit
  static Future<TripReport> generateTripReport(Visit visit) async {
    try {
      final locations = await LocalDatabaseService.getAllLocations();
      
      // Filter locations for this visit
      final visitLocations = locations
          .where((loc) =>
              loc.timestamp.isAfter(visit.startTime) &&
              (visit.endTime == null || loc.timestamp.isBefore(visit.endTime!)))
          .toList();

      final totalDistance = LocationService.calculateTotalDistance(visitLocations);
      final averageSpeed = LocationService.calculateAverageSpeed(visitLocations);
      final duration = visit.endTime?.difference(visit.startTime) ?? Duration.zero;

      return TripReport(
        visitId: visit.id,
        visitType: visit.visitType.toString(),
        startTime: visit.startTime,
        endTime: visit.endTime,
        duration: duration,
        totalDistance: totalDistance,
        averageSpeed: averageSpeed,
        locationPoints: visitLocations.length,
        gpsDistance: visit.totalGpsDistance ?? 0,
        odometerDistance: visit.totalOdometerDistance ?? 0,
        variancePercentage: visit.variancePercentage ?? 0,
        reimbursementAmount: visit.reimbursementAmount ?? 0,
        status: visit.status.toString(),
      );
    } catch (e) {
      print('Error generating trip report: $e');
      rethrow;
    }
  }

  /// Generate daily summary
  static Future<DailySummary> generateDailySummary(DateTime date) async {
    try {
      final allVisits = await LocalDatabaseService.getAllVisits();
      final allAttendance = await LocalDatabaseService.getAllAttendance();

      // Filter for the specific date
      final dayStart = DateTime(date.year, date.month, date.day);
      final dayEnd = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final dayVisits = allVisits
          .where((visit) {
            final startTime = DateTime.parse(visit['startTime'] as String);
            return startTime.isAfter(dayStart) && startTime.isBefore(dayEnd);
          })
          .toList();

      final dayAttendance = allAttendance
          .where((att) {
            final attDate = DateTime.parse(att['date'] as String);
            return attDate.year == date.year &&
                attDate.month == date.month &&
                attDate.day == date.day;
          })
          .toList();

      // Calculate totals
      double totalDistance = 0;
      double totalReimbursement = 0;
      int completedVisits = 0;
      int pendingVisits = 0;

      for (final visit in dayVisits) {
        totalDistance += (visit['totalGpsDistance'] as double?) ?? 0;
        totalReimbursement += (visit['reimbursementAmount'] as double?) ?? 0;

        if (visit['status'] == 'VisitStatus.submitted') {
          completedVisits++;
        } else {
          pendingVisits++;
        }
      }

      return DailySummary(
        date: date,
        totalVisits: dayVisits.length,
        completedVisits: completedVisits,
        pendingVisits: pendingVisits,
        totalDistance: totalDistance,
        totalReimbursement: totalReimbursement,
        attendanceRecords: dayAttendance.length,
      );
    } catch (e) {
      print('Error generating daily summary: $e');
      rethrow;
    }
  }

  /// Generate monthly report
  static Future<MonthlyReport> generateMonthlyReport(int year, int month) async {
    try {
      final allVisits = await LocalDatabaseService.getAllVisits();
      final allAttendance = await LocalDatabaseService.getAllAttendance();

      final monthStart = DateTime(year, month, 1);
      final monthEnd = DateTime(year, month + 1, 0, 23, 59, 59);

      final monthVisits = allVisits
          .where((visit) {
            final startTime = DateTime.parse(visit['startTime'] as String);
            return startTime.isAfter(monthStart) && startTime.isBefore(monthEnd);
          })
          .toList();

      final monthAttendance = allAttendance
          .where((att) {
            final attDate = DateTime.parse(att['date'] as String);
            return attDate.year == year && attDate.month == month;
          })
          .toList();

      // Calculate statistics
      double totalDistance = 0;
      double totalReimbursement = 0;
      int completedVisits = 0;
      int exceptionCases = 0;
      double averageVariance = 0;

      for (final visit in monthVisits) {
        totalDistance += (visit['totalGpsDistance'] as double?) ?? 0;
        totalReimbursement += (visit['reimbursementAmount'] as double?) ?? 0;
        averageVariance += (visit['variancePercentage'] as double?) ?? 0;

        if (visit['status'] == 'VisitStatus.submitted') {
          completedVisits++;
        }
        if (visit['status'] == 'VisitStatus.pendingReview') {
          exceptionCases++;
        }
      }

      if (monthVisits.isNotEmpty) {
        averageVariance /= monthVisits.length;
      }

      return MonthlyReport(
        year: year,
        month: month,
        totalVisits: monthVisits.length,
        completedVisits: completedVisits,
        exceptionCases: exceptionCases,
        totalDistance: totalDistance,
        totalReimbursement: totalReimbursement,
        averageVariance: averageVariance,
        attendanceDays: monthAttendance.length,
      );
    } catch (e) {
      print('Error generating monthly report: $e');
      rethrow;
    }
  }

  /// Get distance verification statistics
  static Future<DistanceVerificationStats> getDistanceVerificationStats() async {
    try {
      final allVisits = await LocalDatabaseService.getAllVisits();

      int totalVerifications = 0;
      int passedVerifications = 0;
      int failedVerifications = 0;
      double averageVariance = 0;

      for (final visit in allVisits) {
        if (visit['totalGpsDistance'] != null && visit['totalOdometerDistance'] != null) {
          totalVerifications++;
          if (visit['isVarianceAcceptable'] == true) {
            passedVerifications++;
          } else {
            failedVerifications++;
          }
          averageVariance += (visit['variancePercentage'] as double?) ?? 0;
        }
      }

      if (totalVerifications > 0) {
        averageVariance /= totalVerifications;
      }

      return DistanceVerificationStats(
        totalVerifications: totalVerifications,
        passedVerifications: passedVerifications,
        failedVerifications: failedVerifications,
        passPercentage: totalVerifications > 0
            ? (passedVerifications / totalVerifications) * 100
            : 0,
        averageVariance: averageVariance,
      );
    } catch (e) {
      print('Error getting verification stats: $e');
      rethrow;
    }
  }

  /// Get reimbursement summary
  static Future<ReimbursementSummary> getReimbursementSummary() async {
    try {
      final allVisits = await LocalDatabaseService.getAllVisits();

      double totalReimbursement = 0;
      double approvedReimbursement = 0;
      double pendingReimbursement = 0;
      int approvedVisits = 0;
      int pendingVisits = 0;

      for (final visit in allVisits) {
        final amount = (visit['reimbursementAmount'] as double?) ?? 0;
        totalReimbursement += amount;

        if (visit['status'] == 'VisitStatus.approved') {
          approvedReimbursement += amount;
          approvedVisits++;
        } else if (visit['status'] == 'VisitStatus.pendingReview') {
          pendingReimbursement += amount;
          pendingVisits++;
        }
      }

      return ReimbursementSummary(
        totalReimbursement: totalReimbursement,
        approvedReimbursement: approvedReimbursement,
        pendingReimbursement: pendingReimbursement,
        approvedVisits: approvedVisits,
        pendingVisits: pendingVisits,
      );
    } catch (e) {
      print('Error getting reimbursement summary: $e');
      rethrow;
    }
  }
}

// Report Models
class TripReport {
  final String visitId;
  final String visitType;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration duration;
  final double totalDistance;
  final double averageSpeed;
  final int locationPoints;
  final double gpsDistance;
  final double odometerDistance;
  final double variancePercentage;
  final double reimbursementAmount;
  final String status;

  TripReport({
    required this.visitId,
    required this.visitType,
    required this.startTime,
    this.endTime,
    required this.duration,
    required this.totalDistance,
    required this.averageSpeed,
    required this.locationPoints,
    required this.gpsDistance,
    required this.odometerDistance,
    required this.variancePercentage,
    required this.reimbursementAmount,
    required this.status,
  });
}

class DailySummary {
  final DateTime date;
  final int totalVisits;
  final int completedVisits;
  final int pendingVisits;
  final double totalDistance;
  final double totalReimbursement;
  final int attendanceRecords;

  DailySummary({
    required this.date,
    required this.totalVisits,
    required this.completedVisits,
    required this.pendingVisits,
    required this.totalDistance,
    required this.totalReimbursement,
    required this.attendanceRecords,
  });
}

class MonthlyReport {
  final int year;
  final int month;
  final int totalVisits;
  final int completedVisits;
  final int exceptionCases;
  final double totalDistance;
  final double totalReimbursement;
  final double averageVariance;
  final int attendanceDays;

  MonthlyReport({
    required this.year,
    required this.month,
    required this.totalVisits,
    required this.completedVisits,
    required this.exceptionCases,
    required this.totalDistance,
    required this.totalReimbursement,
    required this.averageVariance,
    required this.attendanceDays,
  });
}

class DistanceVerificationStats {
  final int totalVerifications;
  final int passedVerifications;
  final int failedVerifications;
  final double passPercentage;
  final double averageVariance;

  DistanceVerificationStats({
    required this.totalVerifications,
    required this.passedVerifications,
    required this.failedVerifications,
    required this.passPercentage,
    required this.averageVariance,
  });
}

class ReimbursementSummary {
  final double totalReimbursement;
  final double approvedReimbursement;
  final double pendingReimbursement;
  final int approvedVisits;
  final int pendingVisits;

  ReimbursementSummary({
    required this.totalReimbursement,
    required this.approvedReimbursement,
    required this.pendingReimbursement,
    required this.approvedVisits,
    required this.pendingVisits,
  });
}
