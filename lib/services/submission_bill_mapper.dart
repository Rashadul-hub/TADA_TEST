import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/models/reimbursement_breakdown.dart';
import 'package:tada_tracking_system/models/status_history_entry.dart';
import 'package:tada_tracking_system/models/visit.dart';
import 'package:tada_tracking_system/models/visit_details.dart';
import 'package:tada_tracking_system/services/backend/bi_submission_service.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';
import 'package:tada_tracking_system/services/visits/reimbursement_service.dart';

/// Maps a local BI submission + visit into a [Bill] for prototype / offline mirror.
///
/// When the ERP bills API is integrated, the server returns the same shape;
/// until then this keeps bill screens in sync with completed visits.
class SubmissionBillMapper {
  SubmissionBillMapper._();

  static Bill toBill({
    required Visit visit,
    required BISubmissionRecord submission,
    String? receiptImagePath,
  }) {
    final billStatus = _mapSubmissionStatus(submission.status, submission.hasExceptions);
    final amount = submission.reimbursementAmount > 0
        ? submission.reimbursementAmount
        : _fallbackAmount(visit);
    final endTime = visit.endTime ?? submission.submittedAt;
    final duration = submission.duration > 0
        ? submission.duration
        : endTime.difference(visit.startTime).inSeconds;

    final odometerDistance = visit.totalOdometerDistance;
    final privateGps = _privateGpsDistance(visit, submission);
    final publicGps = _publicGpsDistance(visit, submission, privateGps);
    final totalGps = visit.visitType == VisitType.mixed
        ? (visit.totalGpsDistance ?? submission.distance)
        : (submission.distance > 0 ? submission.distance : visit.totalGpsDistance);
    final varianceGps = visit.visitType == VisitType.mixed
        ? (privateGps ?? totalGps)
        : totalGps;
    final variance = odometerDistance != null && varianceGps != null && varianceGps > 0
        ? BillValidator.calculateVariancePercent(odometerDistance, varianceGps)
        : visit.variancePercentage;

    final privateSegmentCount = visit.segments
        .where((segment) => segment.segmentType == VisitType.private)
        .length;
    final publicSegmentCount = visit.segments
        .where((segment) => segment.segmentType == VisitType.public)
        .length;

    // Extract odometer images
    String? startOdoImg;
    String? endOdoImg;

    if (visit.visitType == VisitType.private || visit.visitType == VisitType.mixed) {
      // Robust extraction: Search through all segments to find photos
      for (final segment in visit.segments) {
        if (startOdoImg == null && segment.startOdometerImage != null) {
          startOdoImg = segment.startOdometerImage;
        }
        if (segment.endOdometerImage != null) {
          endOdoImg = segment.endOdometerImage;
        }
      }
      
      // Fallback to segments order if loop found nothing
      if (visit.segments.isNotEmpty) {
        startOdoImg ??= visit.segments.first.startOdometerImage;
        endOdoImg ??= visit.segments.last.endOdometerImage;
      }
    }

    final visitDetails = VisitDetails(
      startTime: visit.startTime,
      endTime: endTime,
      duration: duration,
      startOdometer: null,
      endOdometer: null,
      odometerDistance: odometerDistance,
      totalGpsDistance: totalGps,
      privateGpsDistance: visit.visitType == VisitType.private
          ? (visit.totalGpsDistance ?? submission.distance)
          : privateGps,
      publicGpsDistance: visit.visitType == VisitType.public
          ? (visit.totalGpsDistance ?? submission.distance)
          : publicGps,
      variance: variance,
      privateSegments:
          visit.visitType == VisitType.mixed ? privateSegmentCount : null,
      publicSegments:
          visit.visitType == VisitType.mixed ? publicSegmentCount : null,
      startOdometerImagePath: startOdoImg,
      endOdometerImagePath: endOdoImg ?? ((visit.visitType == VisitType.private || visit.visitType == VisitType.mixed)
          ? (receiptImagePath ?? submission.receiptPath)
          : null),
      receiptImagePath: visit.visitType == VisitType.public
          ? (receiptImagePath ?? submission.receiptPath)
          : null,
    );

    final reimbursement = _buildReimbursement(visit, amount, submission);

    final bill = Bill(
      billId: submission.id,
      visitId: submission.visitId,
      officerId: submission.officerId,
      visitType: _parseVisitType(submission.visitType),
      submissionDate: submission.submittedAt,
      status: billStatus,
      statusHistory: [
        StatusHistoryEntry(
          status: billStatus,
          timestamp: submission.submittedAt,
          source: 'mobile_app',
          notes: submission.hasExceptions
              ? 'Submitted with ${submission.exceptionCount} exception(s)'
              : 'Visit submitted waiting for approval',
        ),
      ],
      visitDetails: visitDetails,
      reimbursement: reimbursement,
      hasExceptions: submission.hasExceptions,
      exceptions: const [],
      lastSyncTime: submission.submittedAt,
    );

    BillValidator.validateOrThrow(bill);
    return bill;
  }

  static Map<String, dynamic> toJson({
    required Visit visit,
    required BISubmissionRecord submission,
    String? receiptImagePath,
  }) {
    return toBill(
      visit: visit,
      submission: submission,
      receiptImagePath: receiptImagePath,
    ).toJson();
  }

  static VisitType _parseVisitType(String raw) {
    final normalized = raw.toLowerCase().replaceAll('visittype.', '');
    return VisitType.values.firstWhere(
      (t) => t.name.toLowerCase() == normalized,
      orElse: () => VisitType.public,
    );
  }

  static BillStatus _mapSubmissionStatus(String status, bool hasExceptions) {
    switch (status.toLowerCase()) {
      case 'pending_review':
        return BillStatus.pendingReview;
      case 'approved':
        return BillStatus.approved;
      case 'paid':
        return BillStatus.paid;
      case 'rejected':
        return BillStatus.rejected;
      case 'submitted':
      default:
        return hasExceptions ? BillStatus.pendingReview : BillStatus.submitted;
    }
  }

  static double _fallbackAmount(Visit visit) {
    if (visit.reimbursementAmount != null && visit.reimbursementAmount! > 0) {
      return visit.reimbursementAmount!;
    }
    if (visit.visitType == VisitType.public) {
      return visit.computedPublicTransportCost;
    }
    if (visit.visitType == VisitType.mixed) {
      return ReimbursementService.calculateVisitReimbursement(visit).totalReimbursement;
    }
    if (visit.visitType == VisitType.private) {
      final distance = visit.totalOdometerDistance ?? visit.totalGpsDistance ?? 0;
      if (distance <= 0) return 0;
      return ReimbursementService.calculatePrivateVehicleReimbursement(distance);
    }
    return 0;
  }

  static ReimbursementBreakdown _buildReimbursement(
    Visit visit,
    double fallbackAmount, [
    BISubmissionRecord? submission,
  ]) {
    switch (visit.visitType) {
      case VisitType.public:
        return ReimbursementBreakdown(
          publicAmount: fallbackAmount,
          totalAmount: fallbackAmount,
          finalAmount: fallbackAmount,
        );
      case VisitType.private:
        return ReimbursementBreakdown(
          privateAmount: fallbackAmount,
          totalAmount: fallbackAmount,
          finalAmount: fallbackAmount,
        );
      case VisitType.mixed:
        final calc = ReimbursementService.calculateVisitReimbursement(visit);
        var privateAmount = 0.0;
        var publicAmount = 0.0;

        if (calc.totalReimbursement > 0) {
          for (final entry in calc.breakdown.entries) {
            if (entry.key.toLowerCase().contains('private')) {
              privateAmount += entry.value;
            } else {
              publicAmount += entry.value;
            }
          }
        }

        if (publicAmount <= 0) {
          publicAmount = visit.computedPublicTransportCost;
        }
        if (publicAmount <= 0 && visit.totalPublicTransportCost != null) {
          publicAmount = visit.totalPublicTransportCost!;
        }

        if (privateAmount <= 0 && publicAmount > 0) {
          privateAmount = fallbackAmount - publicAmount;
        } else if (privateAmount <= 0) {
          final privateKm = _privateGpsDistance(visit, submission) ??
              visit.totalOdometerDistance ??
              0;
          if (privateKm > 0) {
            privateAmount =
                ReimbursementService.calculatePrivateVehicleReimbursement(
              privateKm,
            );
          }
        }

        final total = fallbackAmount > 0
            ? fallbackAmount
            : (privateAmount + publicAmount);

        return ReimbursementBreakdown(
          privateAmount: privateAmount,
          publicAmount: publicAmount,
          totalAmount: total,
          finalAmount: total,
        );
    }
  }

  static double? _privateGpsDistance(
    Visit visit, [
    BISubmissionRecord? submission,
  ]) {
    if (visit.visitType == VisitType.private) {
      return visit.totalGpsDistance;
    }
    if (visit.visitType != VisitType.mixed) {
      return null;
    }
    if (visit.segments.isNotEmpty) {
      final total = visit.segments
          .where((segment) => segment.segmentType == VisitType.private)
          .fold(0.0, (sum, segment) => sum + (segment.gpsDistance ?? 0));
      if (total > 0) return total;
    }
    if (visit.totalOdometerDistance != null && visit.totalOdometerDistance! > 0) {
      return visit.totalOdometerDistance;
    }
    return null;
  }

  static double? _publicGpsDistance(
    Visit visit, [
    BISubmissionRecord? submission,
    double? privateGps,
  ]) {
    if (visit.visitType == VisitType.public) {
      return visit.totalGpsDistance;
    }
    if (visit.visitType != VisitType.mixed) {
      return null;
    }
    if (visit.segments.isNotEmpty) {
      final total = visit.segments
          .where((segment) => segment.segmentType == VisitType.public)
          .fold(0.0, (sum, segment) => sum + (segment.gpsDistance ?? 0));
      if (total > 0) return total;
    }
    final totalGps = visit.totalGpsDistance ?? submission?.distance;
    if (totalGps != null && privateGps != null && totalGps > privateGps) {
      return totalGps - privateGps;
    }
    return null;
  }
}
