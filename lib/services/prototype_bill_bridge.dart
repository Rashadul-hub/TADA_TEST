import 'package:flutter/foundation.dart';
import 'package:tada_tracking_system/models/visit.dart';
import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/models/visit_segment.dart';
import 'package:tada_tracking_system/services/backend/bi_submission_service.dart';
import 'package:tada_tracking_system/services/bill_cache_service.dart';
import 'package:tada_tracking_system/services/core/local_database_service.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';
import 'package:tada_tracking_system/services/submission_bill_mapper.dart';

/// Prototype mirror: persists bills locally from visit submissions so bill UI
/// matches production behaviour before `/api/bills/*` is available.
class PrototypeBillBridge {
  PrototypeBillBridge._();

  /// Record or update a bill after a successful BI submission.
  static Future<void> recordFromSubmission({
    required Visit visit,
    required BISubmissionRecord submission,
    String? receiptImagePath,
  }) async {
    await _recordFromSubmission(
      visit: visit,
      submission: submission,
      receiptImagePath: receiptImagePath,
    );
  }

  static Future<bool> _recordFromSubmission({
    required Visit visit,
    required BISubmissionRecord submission,
    String? receiptImagePath,
  }) async {
    try {
      final cache = BillCacheService();
      if (!cache.isInitialized) {
        await cache.initialize();
      }

      final billJson = SubmissionBillMapper.toJson(
        visit: visit,
        submission: submission,
        receiptImagePath: receiptImagePath,
      );

      await cache.upsertBill(billJson);

      if (kDebugMode) {
        print(
          '[PrototypeBillBridge] Bill stored locally (prototype mirror): '
          '${submission.id} (visit ${submission.visitId}, '
          '৳${submission.reimbursementAmount})',
        );
      }
      return true;
    } catch (e, stack) {
      if (kDebugMode) {
        print(
          '[PrototypeBillBridge] Failed to store bill locally '
          '(prototype mirror): $e',
        );
        if (e is BillValidationException) {
          print('[PrototypeBillBridge] Validation errors: ${e.errors}');
        }
        print(stack);
      }
      return false;
    }
  }

  /// Ensures every local submission for [officerId] has a matching cached bill.
  static Future<void> syncFromSubmissions(String officerId) async {
    if (officerId.isEmpty) return;

    try {
      final cache = BillCacheService();
      if (!cache.isInitialized) {
        await cache.initialize();
      }

      final submissions =
          await BISubmissionService.getSubmissionHistory(officerId);

      if (submissions.isEmpty) {
        if (kDebugMode) {
          print('[PrototypeBillBridge] No submissions to sync for $officerId');
        }
        return;
      }

      var synced = 0;
      for (final submission in submissions) {
        final visit = await _loadVisit(submission.visitId);
        if (visit == null) continue;

        final cached = await _recordFromSubmission(
          visit: visit,
          submission: submission,
          receiptImagePath: submission.receiptPath,
        );
        if (cached) synced++;
      }

      if (kDebugMode) {
        print(
          '[PrototypeBillBridge] Synced $synced/${submissions.length} '
          'submission(s) into local bill store (prototype mirror) '
          'for officer $officerId',
        );
      }
    } catch (e, stack) {
      if (kDebugMode) {
        print('[PrototypeBillBridge] syncFromSubmissions failed: $e');
        print(stack);
      }
    }
  }

  static Future<Visit?> _loadVisit(String visitId) async {
    final stored = await LocalDatabaseService.getVisit(visitId);
    if (stored == null) return null;
    return _visitFromStoredMap(Map<String, dynamic>.from(stored));
  }

  static Visit _visitFromStoredMap(Map<String, dynamic> map) {
    VisitType parseType(String? raw) {
      if (raw == null) return VisitType.public;
      final name = raw.contains('.') ? raw.split('.').last : raw;
      return VisitType.values.firstWhere(
        (t) => t.name.toLowerCase() == name.toLowerCase(),
        orElse: () => VisitType.public,
      );
    }

    VisitStatus parseStatus(String? raw) {
      if (raw == null) return VisitStatus.completed;
      final name = raw.contains('.') ? raw.split('.').last : raw;
      return VisitStatus.values.firstWhere(
        (s) => s.name.toLowerCase() == name.toLowerCase(),
        orElse: () => VisitStatus.completed,
      );
    }

    final rawSegments = map['segments'] as List<dynamic>?;
    final segments = rawSegments
            ?.map(
              (segment) => VisitSegment.fromJson(
                Map<String, dynamic>.from(segment as Map),
              ),
            )
            .toList() ??
        const <VisitSegment>[];

    return Visit(
      id: map['id'] as String,
      officerId: map['officerId'] as String,
      visitType: parseType(map['visitType'] as String?),
      status: parseStatus(map['status'] as String?),
      startTime: DateTime.parse(map['startTime'] as String),
      endTime: map['endTime'] != null
          ? DateTime.parse(map['endTime'] as String)
          : null,
      segments: segments,
      totalGpsDistance: (map['totalGpsDistance'] as num?)?.toDouble(),
      totalOdometerDistance: (map['totalOdometerDistance'] as num?)?.toDouble(),
      totalPublicTransportCost:
          (map['totalPublicTransportCost'] as num?)?.toDouble(),
      variancePercentage: (map['variancePercentage'] as num?)?.toDouble(),
      isVarianceAcceptable: map['isVarianceAcceptable'] as bool? ?? true,
      reimbursementAmount: (map['reimbursementAmount'] as num?)?.toDouble(),
      exceptionReason: map['exceptionReason'] as String?,
      notes: map['notes'] as String?,
    );
  }
}
