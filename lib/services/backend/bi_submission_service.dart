import 'package:uuid/uuid.dart';
import '../../models/visit.dart';
import '../../models/app_state.dart';
import '../../models/exception_case.dart';
import '../visits/exception_service.dart';
import '../core/local_database_service.dart';
import '../prototype_bill_bridge.dart';
import '../visits/reimbursement_service.dart';

/// Service for submitting visits to BI (Business Intelligence) system
class BISubmissionService {
  static const Duration _simulatedLatency = Duration(milliseconds: 500);

  /// Submit a visit to BI system
  static Future<BISubmissionResult> submitVisitToBI({
    required Visit visit,
    required String officerId,
    required String deviceId,
    String? receiptImagePath,
  }) async {
    try {
      // Simulate network latency
      await Future.delayed(_simulatedLatency);

      // Validate visit data
      final validation = _validateVisitData(visit);
      if (!validation.isValid) {
        print('❌ [BISubmission] Validation failed: ${validation.errorMessage}');
        return BISubmissionResult.failure(
          message: validation.errorMessage ?? 'Invalid visit data',
          code: 'VALIDATION_ERROR',
        );
      }

      // Check for exceptions (variance, anomalies, etc.)
      final exceptions = await _checkForExceptions(visit);

      final reimbursementAmount = _reimbursementForVisit(visit);

      // Create submission record
      final submissionId = const Uuid().v4();
      final submission = BISubmissionRecord(
        id: submissionId,
        visitId: visit.id,
        officerId: officerId,
        deviceId: deviceId,
        visitType: visit.visitType.toString().split('.').last,
        distance: visit.totalGpsDistance ?? visit.totalOdometerDistance ?? 0,
        duration: visit.totalDuration.inSeconds,
        reimbursementAmount: reimbursementAmount,
        hasExceptions: exceptions.isNotEmpty,
        exceptionCount: exceptions.length,
        submittedAt: DateTime.now(),
        status: exceptions.isNotEmpty ? 'pending_review' : 'submitted',
        receiptPath: receiptImagePath,
      );

      print('💾 [BISubmission] Saving submission: ${submission.id} for officer: $officerId');

      // Save submission record
      await LocalDatabaseService.saveSubmission(submission);

      print('✅ [BISubmission] Submission saved successfully');

      // Save exceptions if any
      if (exceptions.isNotEmpty) {
        for (final exception in exceptions) {
          await ExceptionService.createException(
            visitId: visit.id,
            officerId: officerId,
            exceptionType: exception['type'] as ExceptionType,
            description: exception['description'] as String,
            additionalData: exception['data'] as Map<String, dynamic>?,
          );
        }
      }

      // Update visit status
      final updatedVisit = visit.copyWith(
        status: exceptions.isNotEmpty ? VisitStatus.pendingReview : VisitStatus.submitted,
      );

      await LocalDatabaseService.updateVisit(updatedVisit);

      await PrototypeBillBridge.recordFromSubmission(
        visit: updatedVisit,
        submission: submission,
        receiptImagePath: receiptImagePath,
      );

      return BISubmissionResult.success(
        submissionId: submissionId,
        reimbursementAmount: reimbursementAmount,
        hasExceptions: exceptions.isNotEmpty,
        exceptionCount: exceptions.length,
        message: exceptions.isNotEmpty
            ? 'Visit submitted with exceptions for review'
            : 'Visit submitted successfully',
      );
    } catch (e, stack) {
      print('❌ [BISubmission] Error: $e');
      print('Stack: $stack');
      return BISubmissionResult.failure(
        message: 'Submission failed: $e',
        code: 'SUBMISSION_ERROR',
      );
    }
  }

  /// Validate visit data before submission
  static _ValidationResult _validateVisitData(Visit visit) {
    // Check required fields
    if (visit.id.isEmpty) {
      return _ValidationResult(
        isValid: false,
        errorMessage: 'Visit ID is missing',
      );
    }

    if (visit.officerId.isEmpty) {
      return _ValidationResult(
        isValid: false,
        errorMessage: 'Officer ID is missing',
      );
    }

    if (visit.endTime == null) {
      return _ValidationResult(
        isValid: false,
        errorMessage: 'Visit end time is missing',
      );
    }

    // Check duration - allow 0 duration for edge cases
    final duration = visit.totalDuration;
    if (duration.inSeconds < 0) {
      return _ValidationResult(
        isValid: false,
        errorMessage: 'Visit duration cannot be negative',
      );
    }

    // Check distance based on visit type
    if (visit.visitType == VisitType.public) {
      // Public transport cost can be 0 or null (some visits may not have cost)
      // Just ensure it's not negative if set
      if (visit.totalPublicTransportCost != null && visit.totalPublicTransportCost! < 0) {
        return _ValidationResult(
          isValid: false,
          errorMessage: 'Public transport cost cannot be negative',
        );
      }
    } else if (visit.visitType == VisitType.private) {
      // GPS distance is sufficient for private mode
      if ((visit.totalOdometerDistance == null || visit.totalOdometerDistance! < 0) &&
          (visit.totalGpsDistance == null || visit.totalGpsDistance! < 0)) {
        return _ValidationResult(
          isValid: false,
          errorMessage: 'Distance data is required for private mode',
        );
      }
    } else if (visit.visitType == VisitType.mixed) {
      if (visit.segments.isEmpty) {
        return _ValidationResult(
          isValid: false,
          errorMessage: 'Mixed mode visit must have at least one segment',
        );
      }
    }

    return _ValidationResult(isValid: true);
  }

  /// Check for exceptions in visit data
  static Future<List<Map<String, dynamic>>> _checkForExceptions(Visit visit) async {
    final exceptions = <Map<String, dynamic>>[];

    // Check for variance in private mode
    if (visit.visitType == VisitType.private) {
      if (visit.totalGpsDistance != null &&
          visit.totalOdometerDistance != null &&
          visit.totalOdometerDistance! > 0) {
        final variance = ((visit.totalGpsDistance! - visit.totalOdometerDistance!) /
                visit.totalOdometerDistance!) *
            100;

        // Flag if variance exceeds 10%
        if (variance.abs() > 10) {
          exceptions.add({
            'type': ExceptionType.distanceMismatch,
            'description': 'Distance variance exceeds tolerance: ${variance.toStringAsFixed(2)}%',
            'data': {
              'variance': variance,
              'gpsDistance': visit.totalGpsDistance,
              'odometerDistance': visit.totalOdometerDistance,
            },
          });
        }
      }
    }

    // Check for mixed mode variance
    if (visit.visitType == VisitType.mixed) {
      if (visit.variancePercentage != null && visit.variancePercentage! > 10) {
        exceptions.add({
          'type': ExceptionType.distanceMismatch,
          'description': 'Mixed mode variance exceeds tolerance: ${visit.variancePercentage!.toStringAsFixed(2)}%',
          'data': {
            'variance': visit.variancePercentage,
          },
        });
      }
    }

    // Check for anomalies in GPS data
    if (visit.totalGpsDistance != null && visit.totalGpsDistance! > 500) {
      // Flag unusually long distances
      exceptions.add({
        'type': ExceptionType.locationAnomaly,
        'description': 'Unusually long distance recorded: ${visit.totalGpsDistance!.toStringAsFixed(2)} km',
        'data': {
          'distance': visit.totalGpsDistance,
        },
      });
    }

    // Check for unusually short visits (less than 30 seconds - likely a test or error)
    if (visit.totalDuration.inSeconds < 30) {
      exceptions.add({
        'type': ExceptionType.locationAnomaly,
        'description': 'Visit duration is very short: ${visit.totalDuration.inSeconds} seconds',
        'data': {
          'duration': visit.totalDuration.inSeconds,
        },
      });
    }

    return exceptions;
  }

  static double _reimbursementForVisit(Visit visit) {
    if (visit.reimbursementAmount != null && visit.reimbursementAmount! > 0) {
      return visit.reimbursementAmount!;
    }
    switch (visit.visitType) {
      case VisitType.public:
        return visit.computedPublicTransportCost;
      case VisitType.mixed:
        return ReimbursementService.calculateVisitReimbursement(visit).totalReimbursement;
      case VisitType.private:
        final distance = visit.totalOdometerDistance ?? visit.totalGpsDistance ?? 0;
        if (distance <= 0) return 0;
        return ReimbursementService.calculatePrivateVehicleReimbursement(distance);
    }
  }

  /// Get submission history for an officer
  // static Future<List<BISubmissionRecord>> getSubmissionHistory(String officerId) async {
  //   try {
  //     final submissions = await LocalDatabaseService.getSubmissionsByOfficer(officerId);
  //     return submissions.map((submission) {
  //       if (submission is BISubmissionRecord) {
  //         return submission;
  //       } else if (submission is Map<String, dynamic>) {
  //         return BISubmissionRecord.fromMap(submission);
  //       }
  //       return null;
  //     }).whereType<BISubmissionRecord>().toList();
  //   } catch (e) {
  //     return [];
  //   }
  // }
  static Future<List<BISubmissionRecord>> getSubmissionHistory(String officerId) async {
    try {
      final List<dynamic> submissions = await LocalDatabaseService.getSubmissionsByOfficer(officerId);

      return submissions.map((submission) {
        if (submission is BISubmissionRecord) {
          return submission;
        } else if (submission is Map<String, dynamic>) {
          return BISubmissionRecord.fromMap(submission);
        }
        return null;
      }).whereType<BISubmissionRecord>().toList();
    } catch (e) {
      return [];
    }
  }

  /// Get submission status
  static Future<BISubmissionRecord?> getSubmissionStatus(String submissionId) async {
    try {
      final dynamic submission = await LocalDatabaseService.getSubmission(submissionId);

      if (submission == null) return null;

      if (submission is BISubmissionRecord) {
        return submission;
      }
      // if (submission is Map<String, dynamic>) {
      //   return BISubmissionRecord.fromMap(submission);
      // }

      if(submission is Map){
        return BISubmissionRecord.fromMap(Map<String , dynamic>.from(submission));
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

class _ValidationResult {
  final bool isValid;
  final String? errorMessage;

  _ValidationResult({
    required this.isValid,
    this.errorMessage,
  });
}

class BISubmissionRecord {
  final String id;
  final String visitId;
  final String officerId;
  final String deviceId;
  final String visitType;
  final double distance;
  final int duration;
  final double reimbursementAmount;
  final bool hasExceptions;
  final int exceptionCount;
  final DateTime submittedAt;
  final String status; // submitted, pending_review, approved, rejected
  final String? receiptPath;

  BISubmissionRecord({
    required this.id,
    required this.visitId,
    required this.officerId,
    required this.deviceId,
    required this.visitType,
    required this.distance,
    required this.duration,
    required this.reimbursementAmount,
    required this.hasExceptions,
    required this.exceptionCount,
    required this.submittedAt,
    required this.status,
    this.receiptPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'visitId': visitId,
      'officerId': officerId,
      'deviceId': deviceId,
      'visitType': visitType,
      'distance': distance,
      'duration': duration,
      'reimbursementAmount': reimbursementAmount,
      'hasExceptions': hasExceptions,
      'exceptionCount': exceptionCount,
      'submittedAt': submittedAt.toIso8601String(),
      'status': status,
      if (receiptPath != null) 'receiptPath': receiptPath,
    };
  }

  factory BISubmissionRecord.fromMap(Map<String, dynamic> map) {
    return BISubmissionRecord(
      id: map['id'] as String,
      visitId: map['visitId'] as String,
      officerId: map['officerId'] as String,
      deviceId: map['deviceId'] as String,
      visitType: map['visitType'] as String,
      distance: (map['distance'] as num).toDouble(),
      duration: map['duration'] as int,
      reimbursementAmount: (map['reimbursementAmount'] as num).toDouble(),
      hasExceptions: map['hasExceptions'] as bool,
      exceptionCount: map['exceptionCount'] as int,
      submittedAt: DateTime.parse(map['submittedAt'] as String),
      status: map['status'] as String,
      receiptPath: map['receiptPath'] as String?,
    );
  }
}

class BISubmissionResult {
  final bool success;
  final String message;
  final String? code;
  final String? submissionId;
  final double? reimbursementAmount;
  final bool? hasExceptions;
  final int? exceptionCount;

  BISubmissionResult._({
    required this.success,
    required this.message,
    this.code,
    this.submissionId,
    this.reimbursementAmount,
    this.hasExceptions,
    this.exceptionCount,
  });

  factory BISubmissionResult.success({
    required String submissionId,
    required double reimbursementAmount,
    required bool hasExceptions,
    required int exceptionCount,
    required String message,
  }) {
    return BISubmissionResult._(
      success: true,
      message: message,
      submissionId: submissionId,
      reimbursementAmount: reimbursementAmount,
      hasExceptions: hasExceptions,
      exceptionCount: exceptionCount,
    );
  }

  factory BISubmissionResult.failure({
    required String message,
    required String code,
  }) {
    return BISubmissionResult._(
      success: false,
      message: message,
      code: code,
    );
  }
}
