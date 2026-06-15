import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/models/status_history_entry.dart';

/// Validation failures for bill data returned from the API.
class BillValidationException implements Exception {
  final String message;
  final List<String> errors;

  const BillValidationException(this.message, this.errors);

  @override
  String toString() => message;
}

/// Validates bill payloads per Requirement 12.
class BillValidator {
  BillValidator._();

  static const double varianceThresholdPercent = 15.0;

  /// Variance % = |odometer − gps| / odometer × 100 (per requirements).
  static double? calculateVariancePercent(double odometerDistance, double gpsDistance) {
    if (odometerDistance <= 0) return null;
    return ((odometerDistance - gpsDistance).abs() / odometerDistance) * 100;
  }

  static List<String> validate(Bill bill) {
    final errors = <String>[];

    if (bill.billId.trim().isEmpty) errors.add('billId is required');
    if (bill.visitId.trim().isEmpty) errors.add('visitId is required');
    if (bill.officerId.trim().isEmpty) errors.add('officerId is required');
    if (bill.reimbursement.finalAmount <= 0) {
      errors.add('reimbursement.finalAmount must be positive');
    }
    if (bill.reimbursement.totalAmount <= 0) {
      errors.add('reimbursement.totalAmount must be positive');
    }

    final visit = bill.visitDetails;

    if (bill.visitType == VisitType.private || bill.visitType == VisitType.mixed) {
      final odo = visit.odometerDistance;
      if (odo == null || odo <= 0) {
        errors.add('odometerDistance must be greater than zero');
      }
    }

    final gps = visit.totalGpsDistance ?? visit.privateGpsDistance;
    if (gps == null || gps <= 0) {
      errors.add('GPS distance must be greater than zero');
    }

    if (visit.odometerDistance != null && visit.variance != null) {
      // Mixed visits: variance is odometer vs private GPS, not total route GPS.
      final gpsForVariance = bill.visitType == VisitType.mixed
          ? (visit.privateGpsDistance ?? visit.totalGpsDistance)
          : visit.totalGpsDistance;
      if (gpsForVariance != null && gpsForVariance > 0) {
        final expected = calculateVariancePercent(
          visit.odometerDistance!,
          gpsForVariance,
        );
        if (expected != null && (visit.variance! - expected).abs() > 0.5) {
          errors.add(
            'variance mismatch (expected ~${expected.toStringAsFixed(2)}%, got ${visit.variance!.toStringAsFixed(2)}%)',
          );
        }
      }
    }

    if (!_isChronological(bill.statusHistory)) {
      errors.add('statusHistory is not in chronological order');
    }

    return errors;
  }

  static void validateOrThrow(Bill bill) {
    final errors = validate(bill);
    if (errors.isNotEmpty) {
      throw BillValidationException(
        'Unable to display bill details. Please try again later.',
        errors,
      );
    }
  }

  static bool _isChronological(List<StatusHistoryEntry> history) {
    if (history.length < 2) return true;
    for (var i = 1; i < history.length; i++) {
      if (history[i].timestamp.isBefore(history[i - 1].timestamp)) {
        return false;
      }
    }
    return true;
  }
}

/// Parses API enum strings case-insensitively.
class BillJsonParser {
  static VisitType parseVisitType(dynamic raw) {
    final value = raw.toString().trim().toLowerCase().replaceAll('_', '');
    return VisitType.values.firstWhere(
      (e) => e.name.toLowerCase() == value,
      orElse: () => throw FormatException('Unknown visitType: $raw'),
    );
  }

  static BillStatus parseBillStatus(dynamic raw) {
    final value = raw.toString().trim().toLowerCase().replaceAll('_', '');
    return BillStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value,
      orElse: () => throw FormatException('Unknown status: $raw'),
    );
  }
}
