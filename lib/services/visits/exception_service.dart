import 'package:hive/hive.dart';
import 'package:tada_tracking_system/models/exception_case.dart';

class ExceptionService {
  static const String _exceptionBoxName = 'exceptions';

  /// Initialize exception storage
  static Future<void> initializeExceptions() async {
    try {
      if (!Hive.isBoxOpen(_exceptionBoxName)) {
        await Hive.openBox<Map>(_exceptionBoxName);
      }
    } catch (e) {
      throw Exception('Failed to initialize exceptions: $e');
    }
  }

  /// Create a new exception case
  static Future<ExceptionCase> createException({
    required String visitId,
    required String officerId,
    required ExceptionType exceptionType,
    required String description,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      
      final exception = ExceptionCase(
        id: 'EXC_${DateTime.now().millisecondsSinceEpoch}',
        visitId: visitId,
        officerId: officerId,
        exceptionType: exceptionType,
        status: ExceptionStatus.pending,
        description: description,
        createdAt: DateTime.now(),
        additionalData: additionalData,
      );

      await box.put(exception.id, exception.toMap());
      return exception;
    } catch (e) {
      throw Exception('Failed to create exception: $e');
    }
  }

  /// Get exception by ID
  static Future<ExceptionCase?> getException(String exceptionId) async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      final data = box.get(exceptionId);
      
      if (data != null) {
        return ExceptionCase.fromMap(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get exception: $e');
    }
  }

  /// Get all exceptions for a visit
  static Future<List<ExceptionCase>> getVisitExceptions(String visitId) async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      final exceptions = <ExceptionCase>[];

      for (var value in box.values) {
        final exception = ExceptionCase.fromMap(Map<String, dynamic>.from(value));
        if (exception.visitId == visitId) {
          exceptions.add(exception);
        }
      }

      return exceptions;
    } catch (e) {
      throw Exception('Failed to get visit exceptions: $e');
    }
  }

  /// Get all pending exceptions
  static Future<List<ExceptionCase>> getPendingExceptions() async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      final exceptions = <ExceptionCase>[];

      for (var value in box.values) {
        final exception = ExceptionCase.fromMap(Map<String, dynamic>.from(value));
        if (exception.status == ExceptionStatus.pending) {
          exceptions.add(exception);
        }
      }

      return exceptions;
    } catch (e) {
      throw Exception('Failed to get pending exceptions: $e');
    }
  }

  /// Update exception status
  static Future<ExceptionCase> updateExceptionStatus(
    String exceptionId,
    ExceptionStatus newStatus, {
    String? reviewerNotes,
    String? reviewerId,
  }) async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      final data = box.get(exceptionId);

      if (data == null) {
        throw Exception('Exception not found');
      }

      final exception = ExceptionCase.fromMap(Map<String, dynamic>.from(data));
      
      final updatedException = exception.copyWith(
        status: newStatus,
        reviewerNotes: reviewerNotes ?? exception.reviewerNotes,
        reviewerId: reviewerId ?? exception.reviewerId,
        resolvedAt: newStatus != ExceptionStatus.pending ? DateTime.now() : null,
      );

      await box.put(exceptionId, updatedException.toMap());
      return updatedException;
    } catch (e) {
      throw Exception('Failed to update exception status: $e');
    }
  }

  /// Create variance mismatch exception
  static Future<ExceptionCase> createVarianceMismatchException({
    required String visitId,
    required String officerId,
    required double variance,
    required double claimedAmount,
  }) async {
    try {
      return await createException(
        visitId: visitId,
        officerId: officerId,
        exceptionType: ExceptionType.distanceMismatch,
        description: 'Variance mismatch: ${variance.toStringAsFixed(2)}%',
        additionalData: {
          'variance': variance,
          'claimedAmount': claimedAmount,
        },
      );
    } catch (e) {
      throw Exception('Failed to create variance exception: $e');
    }
  }

  /// Create GPS failure exception
  static Future<ExceptionCase> createGpsFailureException({
    required String visitId,
    required String officerId,
    required String reason,
  }) async {
    try {
      return await createException(
        visitId: visitId,
        officerId: officerId,
        exceptionType: ExceptionType.locationAnomaly,
        description: 'GPS failure: $reason',
      );
    } catch (e) {
      throw Exception('Failed to create GPS exception: $e');
    }
  }

  /// Get exception statistics
  static Future<Map<String, int>> getExceptionStats() async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      final stats = <String, int>{
        'total': 0,
        'pending': 0,
        'underReview': 0,
        'approved': 0,
        'rejected': 0,
        'resolved': 0,
      };

      for (var value in box.values) {
        final exception = ExceptionCase.fromMap(Map<String, dynamic>.from(value));
        stats['total'] = (stats['total'] ?? 0) + 1;
        
        final statusKey = exception.status.toString().split('.').last;
        stats[statusKey] = (stats[statusKey] ?? 0) + 1;
      }

      return stats;
    } catch (e) {
      throw Exception('Failed to get exception stats: $e');
    }
  }

  /// Delete an exception
  static Future<void> deleteException(String exceptionId) async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      await box.delete(exceptionId);
    } catch (e) {
      throw Exception('Failed to delete exception: $e');
    }
  }

  /// Clear all exceptions
  static Future<void> clearAllExceptions() async {
    try {
      final box = Hive.box<Map>(_exceptionBoxName);
      await box.clear();
    } catch (e) {
      throw Exception('Failed to clear exceptions: $e');
    }
  }
}
