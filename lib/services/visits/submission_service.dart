import 'package:hive/hive.dart';
import '../../models/exception_case.dart';
import '../../models/visit.dart';
class SubmissionRecord {
  final String id;
  final String visitId;
  final DateTime submittedAt;
  final String status; // pending, submitted, approved, rejected
  final double totalAmount;
  final int totalDistance;
  final String mode; // public, private, mixed
  final List<String> exceptionIds;
  final String? remarks;

  SubmissionRecord({
    required this.id,
    required this.visitId,
    required this.submittedAt,
    required this.status,
    required this.totalAmount,
    required this.totalDistance,
    required this.mode,
    required this.exceptionIds,
    this.remarks,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'visitId': visitId,
      'submittedAt': submittedAt.toIso8601String(),
      'status': status,
      'totalAmount': totalAmount,
      'totalDistance': totalDistance,
      'mode': mode,
      'exceptionIds': exceptionIds,
      'remarks': remarks,
    };
  }

  factory SubmissionRecord.fromMap(Map<String, dynamic> map) {
    return SubmissionRecord(
      id: map['id'] ?? '',
      visitId: map['visitId'] ?? '',
      submittedAt: DateTime.parse(map['submittedAt'] ?? DateTime.now().toIso8601String()),
      status: map['status'] ?? 'pending',
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      totalDistance: map['totalDistance'] ?? 0,
      mode: map['mode'] ?? 'public',
      exceptionIds: List<String>.from(map['exceptionIds'] ?? []),
      remarks: map['remarks'],
    );
  }
}

class SubmissionService {
  static const String _submissionBoxName = 'submissions';
  static const String _submissionHistoryBoxName = 'submission_history';

  /// Initialize submission storage
  static Future<void> initializeSubmissions() async {
    try {
      if (!Hive.isBoxOpen(_submissionBoxName)) {
        await Hive.openBox<Map>(_submissionBoxName);
      }
      if (!Hive.isBoxOpen(_submissionHistoryBoxName)) {
        await Hive.openBox<Map>(_submissionHistoryBoxName);
      }
    } catch (e) {
      throw Exception('Failed to initialize submissions: $e');
    }
  }

  /// Create a new submission from a visit
  static Future<SubmissionRecord> createSubmission({
    required Visit visit,
    required List<ExceptionCase> exceptions,
    required double totalAmount,
  }) async {
    try {
      final box = Hive.box<Map>(_submissionBoxName);
      
      final submission = SubmissionRecord(
        id: 'SUB_${DateTime.now().millisecondsSinceEpoch}',
        visitId: visit.id,
        submittedAt: DateTime.now(),
        status: 'pending',
        totalAmount: totalAmount,
        totalDistance: visit.totalDistance.toInt(),
        mode: visit.mode,
        exceptionIds: exceptions.map((e) => e.id).toList(),
      );

      await box.put(submission.id, submission.toMap());
      return submission;
    } catch (e) {
      throw Exception('Failed to create submission: $e');
    }
  }

  /// Get a submission by ID
  static Future<SubmissionRecord?> getSubmission(String submissionId) async {
    try {
      final box = Hive.box<Map>(_submissionBoxName);
      final data = box.get(submissionId);
      
      if (data != null) {
        return SubmissionRecord.fromMap(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get submission: $e');
    }
  }

  /// Get all pending submissions
  static Future<List<SubmissionRecord>> getPendingSubmissions() async {
    try {
      final box = Hive.box<Map>(_submissionBoxName);
      final submissions = <SubmissionRecord>[];

      for (var value in box.values) {
        final submission = SubmissionRecord.fromMap(Map<String, dynamic>.from(value));
        if (submission.status == 'pending') {
          submissions.add(submission);
        }
      }

      return submissions;
    } catch (e) {
      throw Exception('Failed to get pending submissions: $e');
    }
  }

  /// Submit a submission (change status to submitted)
  static Future<SubmissionRecord> submitSubmission(
    String submissionId, {
    String? remarks,
  }) async {
    try {
      final box = Hive.box<Map>(_submissionBoxName);
      final data = box.get(submissionId);

      if (data == null) {
        throw Exception('Submission not found');
      }

      final submission = SubmissionRecord.fromMap(Map<String, dynamic>.from(data));
      
      final updatedSubmission = SubmissionRecord(
        id: submission.id,
        visitId: submission.visitId,
        submittedAt: submission.submittedAt,
        status: 'submitted',
        totalAmount: submission.totalAmount,
        totalDistance: submission.totalDistance,
        mode: submission.mode,
        exceptionIds: submission.exceptionIds,
        remarks: remarks ?? submission.remarks,
      );

      await box.put(submissionId, updatedSubmission.toMap());
      
      // Add to history
      await _addToHistory(updatedSubmission);
      
      return updatedSubmission;
    } catch (e) {
      throw Exception('Failed to submit submission: $e');
    }
  }

  /// Update submission status
  static Future<SubmissionRecord> updateSubmissionStatus(
    String submissionId,
    String newStatus, {
    String? remarks,
  }) async {
    try {
      final box = Hive.box<Map>(_submissionBoxName);
      final data = box.get(submissionId);

      if (data == null) {
        throw Exception('Submission not found');
      }

      final submission = SubmissionRecord.fromMap(Map<String, dynamic>.from(data));
      
      final updatedSubmission = SubmissionRecord(
        id: submission.id,
        visitId: submission.visitId,
        submittedAt: submission.submittedAt,
        status: newStatus,
        totalAmount: submission.totalAmount,
        totalDistance: submission.totalDistance,
        mode: submission.mode,
        exceptionIds: submission.exceptionIds,
        remarks: remarks ?? submission.remarks,
      );

      await box.put(submissionId, updatedSubmission.toMap());
      return updatedSubmission;
    } catch (e) {
      throw Exception('Failed to update submission status: $e');
    }
  }

  /// Get submission history
  static Future<List<SubmissionRecord>> getSubmissionHistory({
    int limit = 50,
  }) async {
    try {
      final box = Hive.box<Map>(_submissionHistoryBoxName);
      final submissions = <SubmissionRecord>[];

      for (var value in box.values) {
        submissions.add(SubmissionRecord.fromMap(Map<String, dynamic>.from(value)));
      }

      // Sort by submitted date (newest first)
      submissions.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

      return submissions.take(limit).toList();
    } catch (e) {
      throw Exception('Failed to get submission history: $e');
    }
  }

  /// Calculate total reimbursement amount
  static double calculateTotalAmount({
    required int totalDistance,
    required double ratePerKm,
    required List<ExceptionCase> exceptions,
  }) {
    double baseAmount = totalDistance * ratePerKm;
    
    // Add exception amounts if applicable
    double exceptionAmount = 0;
    for (var exception in exceptions) {
      if (exception.status == 'approved') {
        exceptionAmount += exception.claimedAmount;
      }
    }

    return baseAmount + exceptionAmount;
  }

  /// Delete a submission
  static Future<void> deleteSubmission(String submissionId) async {
    try {
      final box = Hive.box<Map>(_submissionBoxName);
      await box.delete(submissionId);
    } catch (e) {
      throw Exception('Failed to delete submission: $e');
    }
  }

  /// Clear all submissions
  static Future<void> clearAllSubmissions() async {
    try {
      final box = Hive.box<Map>(_submissionBoxName);
      await box.clear();
    } catch (e) {
      throw Exception('Failed to clear submissions: $e');
    }
  }

  /// Private helper to add submission to history
  static Future<void> _addToHistory(SubmissionRecord submission) async {
    try {
      final box = Hive.box<Map>(_submissionHistoryBoxName);
      await box.put(submission.id, submission.toMap());
    } catch (e) {
      // Log but don't throw - history is not critical
      print('Failed to add to history: $e');
    }
  }
}
