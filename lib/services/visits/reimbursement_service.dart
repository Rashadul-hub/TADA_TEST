import '../../models/visit.dart';
import '../../models/visit_segment.dart';

class ReimbursementService {
  // Reimbursement rates (can be configured from admin panel)
  static const double PRIVATE_VEHICLE_RATE_PER_KM = 5.0; // Currency units per km
  static const double PUBLIC_TRANSPORT_REIMBURSEMENT_RATE = 1.0; // 100% reimbursement

  /// Calculate reimbursement for private vehicle mode
  static double calculatePrivateVehicleReimbursement(double distance) {
    return distance * PRIVATE_VEHICLE_RATE_PER_KM;
  }

  /// Calculate reimbursement for public transport
  static double calculatePublicTransportReimbursement(double cost) {
    return cost * PUBLIC_TRANSPORT_REIMBURSEMENT_RATE;
  }

  /// Calculate total reimbursement for a visit
  static ReimbursementCalculation calculateVisitReimbursement(Visit visit) {
    double totalReimbursement = 0;
    final breakdown = <String, double>{};

    if (visit.visitType.name == 'private') {
      // Private vehicle mode
      if (visit.totalOdometerDistance != null && visit.totalOdometerDistance! > 0) {
        final amount = calculatePrivateVehicleReimbursement(visit.totalOdometerDistance!);
        totalReimbursement += amount;
        breakdown['Private Vehicle'] = amount;
      }
    } else if (visit.visitType.name == 'public') {
      // Public transport mode
      if (visit.totalPublicTransportCost != null && visit.totalPublicTransportCost! > 0) {
        final amount = calculatePublicTransportReimbursement(visit.totalPublicTransportCost!);
        totalReimbursement += amount;
        breakdown['Public Transport'] = amount;
      }
    } else if (visit.visitType.name == 'mixed') {
      // Mixed mode - calculate for each segment
      for (final segment in visit.segments) {
        if (segment.segmentType.name == 'private' && segment.odometerDistance != null) {
          final amount = calculatePrivateVehicleReimbursement(segment.odometerDistance!);
          totalReimbursement += amount;
          breakdown['Private Segment ${segment.id}'] = amount;
        } else if (segment.segmentType.name == 'public' &&
            segment.publicTransportCost != null) {
          final amount = calculatePublicTransportReimbursement(segment.publicTransportCost!);
          totalReimbursement += amount;
          breakdown['Public Segment ${segment.id}'] = amount;
        }
      }
    }

    return ReimbursementCalculation(
      totalReimbursement: totalReimbursement,
      breakdown: breakdown,
      currency: 'USD',
    );
  }

  /// Calculate reimbursement for a single segment
  static double calculateSegmentReimbursement(VisitSegment segment) {
    if (segment.segmentType.name == 'private' && segment.odometerDistance != null) {
      return calculatePrivateVehicleReimbursement(segment.odometerDistance!);
    } else if (segment.segmentType.name == 'public' && segment.publicTransportCost != null) {
      return calculatePublicTransportReimbursement(segment.publicTransportCost!);
    }
    return 0;
  }

  /// Apply deductions or adjustments to reimbursement
  static double applyAdjustments(
    double baseReimbursement, {
    double? deductionPercentage,
    double? flatDeduction,
  }) {
    double adjusted = baseReimbursement;

    if (deductionPercentage != null && deductionPercentage > 0) {
      adjusted -= (baseReimbursement * deductionPercentage / 100);
    }

    if (flatDeduction != null && flatDeduction > 0) {
      adjusted -= flatDeduction;
    }

    return adjusted < 0 ? 0 : adjusted;
  }
}

class ReimbursementCalculation {
  final double totalReimbursement;
  final Map<String, double> breakdown;
  final String currency;

  ReimbursementCalculation({
    required this.totalReimbursement,
    required this.breakdown,
    required this.currency,
  });

  String get formattedTotal => '$currency ${totalReimbursement.toStringAsFixed(2)}';

  String get breakdownSummary {
    final items = breakdown.entries.map((e) => '${e.key}: $currency ${e.value.toStringAsFixed(2)}');
    return items.join('\n');
  }
}
