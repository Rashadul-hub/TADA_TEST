import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/bi_verification_service.dart';
import 'package:tada_tracking_system/services/backend/http_client_service.dart';
import 'package:tada_tracking_system/services/backend/error_handler_service.dart';
import 'package:tada_tracking_system/services/backend/audit_logger.dart';
import 'package:tada_tracking_system/models/backend/bi_verification_models.dart';

void main() {
  group('BiVerificationService', () {
    late BiVerificationService service;
    late HttpClientService httpClient;
    late ErrorHandlerService errorHandler;
    late AuditLogger auditLogger;

    setUp(() {
      service = BiVerificationService();
      httpClient = HttpClientService();
      errorHandler = ErrorHandlerService();
      auditLogger = AuditLogger();

      errorHandler.initialize();
      service.initialize(
        httpClient: httpClient,
        errorHandler: errorHandler,
        auditLogger: auditLogger,
      );
    });

    group('Initialization', () {
      test('singleton instance returns same object', () {
        final instance1 = BiVerificationService();
        final instance2 = BiVerificationService();
        expect(identical(instance1, instance2), true);
      });

      test('initialize completes without error', () {
        final newService = BiVerificationService();
        expect(
          () => newService.initialize(
            httpClient: httpClient,
            errorHandler: errorHandler,
            auditLogger: auditLogger,
          ),
          returnsNormally,
        );
      });
    });

    group('calculateVariance', () {
      test('calculates variance correctly for equal distances', () {
        final variance = service.calculateVariance(
          gpsDistance: 100.0,
          odometerDistance: 100.0,
        );
        expect(variance, 0.0);
      });

      test('calculates variance correctly when GPS > odometer', () {
        final variance = service.calculateVariance(
          gpsDistance: 115.0,
          odometerDistance: 100.0,
        );
        expect(variance, 15.0);
      });

      test('calculates variance correctly when GPS < odometer', () {
        final variance = service.calculateVariance(
          gpsDistance: 85.0,
          odometerDistance: 100.0,
        );
        expect(variance, 15.0);
      });

      test('calculates variance correctly for small differences', () {
        final variance = service.calculateVariance(
          gpsDistance: 100.5,
          odometerDistance: 100.0,
        );
        expect(variance, closeTo(0.5, 0.01));
      });

      test('calculates variance correctly for large differences', () {
        final variance = service.calculateVariance(
          gpsDistance: 200.0,
          odometerDistance: 100.0,
        );
        expect(variance, 100.0);
      });

      test('handles zero GPS distance', () {
        final variance = service.calculateVariance(
          gpsDistance: 0.0,
          odometerDistance: 100.0,
        );
        expect(variance, 100.0);
      });

      test('handles zero odometer distance gracefully', () {
        final variance = service.calculateVariance(
          gpsDistance: 50.0,
          odometerDistance: 0.0,
        );
        expect(variance, 100.0);
      });

      test('handles both distances zero', () {
        final variance = service.calculateVariance(
          gpsDistance: 0.0,
          odometerDistance: 0.0,
        );
        // When both distances are zero, they're equal, so variance is 0%
        expect(variance, 0.0);
      });

      test('throws AppException for negative GPS distance', () {
        expect(
          () => service.calculateVariance(
            gpsDistance: -10.0,
            odometerDistance: 100.0,
          ),
          throwsA(isA<AppException>()
              .having((e) => e.type, 'type', ErrorType.validationError)
              .having((e) => e.message, 'message',
                  contains('Distance values cannot be negative'))),
        );
      });

      test('throws AppException for negative odometer distance', () {
        expect(
          () => service.calculateVariance(
            gpsDistance: 100.0,
            odometerDistance: -10.0,
          ),
          throwsA(isA<AppException>()
              .having((e) => e.type, 'type', ErrorType.validationError)
              .having((e) => e.message, 'message',
                  contains('Distance values cannot be negative'))),
        );
      });

      test('calculates variance for very small distances', () {
        final variance = service.calculateVariance(
          gpsDistance: 0.001,
          odometerDistance: 0.001,
        );
        expect(variance, 0.0);
      });

      test('calculates variance for very large distances', () {
        final variance = service.calculateVariance(
          gpsDistance: 500.0,
          odometerDistance: 500.0,
        );
        expect(variance, 0.0);
      });

      test('variance calculation is consistent for same inputs', () {
        final variance1 = service.calculateVariance(
          gpsDistance: 120.0,
          odometerDistance: 100.0,
        );
        final variance2 = service.calculateVariance(
          gpsDistance: 120.0,
          odometerDistance: 100.0,
        );
        expect(variance1, variance2);
      });

      test('variance is symmetric (absolute difference)', () {
        final variance1 = service.calculateVariance(
          gpsDistance: 120.0,
          odometerDistance: 100.0,
        );
        final variance2 = service.calculateVariance(
          gpsDistance: 80.0,
          odometerDistance: 100.0,
        );
        expect(variance1, variance2);
      });
    });

    group('isVarianceAcceptable', () {
      test('returns true when variance equals threshold', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 15.0,
          threshold: 15.0,
        );
        expect(acceptable, true);
      });

      test('returns true when variance is below threshold', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 10.0,
          threshold: 15.0,
        );
        expect(acceptable, true);
      });

      test('returns false when variance exceeds threshold', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 20.0,
          threshold: 15.0,
        );
        expect(acceptable, false);
      });

      test('returns true for zero variance', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 0.0,
          threshold: 15.0,
        );
        expect(acceptable, true);
      });

      test('uses default threshold of 15% when not specified', () {
        final acceptable1 = service.isVarianceAcceptable(variance: 14.0);
        final acceptable2 = service.isVarianceAcceptable(variance: 16.0);
        expect(acceptable1, true);
        expect(acceptable2, false);
      });

      test('handles custom threshold values', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 10.0,
          threshold: 5.0,
        );
        expect(acceptable, false);
      });

      test('throws AppException for negative variance', () {
        expect(
          () => service.isVarianceAcceptable(
            variance: -5.0,
            threshold: 15.0,
          ),
          throwsA(isA<AppException>()
              .having((e) => e.type, 'type', ErrorType.validationError)
              .having((e) => e.message, 'message',
                  contains('Variance cannot be negative'))),
        );
      });

      test('throws AppException for negative threshold', () {
        expect(
          () => service.isVarianceAcceptable(
            variance: 10.0,
            threshold: -5.0,
          ),
          throwsA(isA<AppException>()
              .having((e) => e.type, 'type', ErrorType.validationError)
              .having((e) => e.message, 'message',
                  contains('Threshold must be between 0 and 100'))),
        );
      });

      test('throws AppException for threshold > 100', () {
        expect(
          () => service.isVarianceAcceptable(
            variance: 10.0,
            threshold: 101.0,
          ),
          throwsA(isA<AppException>()
              .having((e) => e.type, 'type', ErrorType.validationError)
              .having((e) => e.message, 'message',
                  contains('Threshold must be between 0 and 100'))),
        );
      });

      test('handles threshold of 0%', () {
        final acceptable1 = service.isVarianceAcceptable(
          variance: 0.0,
          threshold: 0.0,
        );
        final acceptable2 = service.isVarianceAcceptable(
          variance: 0.1,
          threshold: 0.0,
        );
        expect(acceptable1, true);
        expect(acceptable2, false);
      });

      test('handles threshold of 100%', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 99.9,
          threshold: 100.0,
        );
        expect(acceptable, true);
      });

      test('handles very small variance values', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 0.001,
          threshold: 15.0,
        );
        expect(acceptable, true);
      });

      test('handles variance exactly at boundary', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 15.0,
          threshold: 15.0,
        );
        expect(acceptable, true);
      });
    });

    group('BiVerificationRequest', () {
      test('constructs valid request', () {
        final now = DateTime.now();
        final request = BiVerificationRequest(
          visitId: 'visit-123',
          variance: 12.5,
          gpsDistance: 112.5,
          odometerDistance: 100.0,
          submittedAt: now,
        );

        expect(request.visitId, 'visit-123');
        expect(request.variance, 12.5);
        expect(request.gpsDistance, 112.5);
        expect(request.odometerDistance, 100.0);
        expect(request.submittedAt, now);
      });

      test('toJson produces valid JSON', () {
        final now = DateTime.now();
        final request = BiVerificationRequest(
          visitId: 'visit-123',
          variance: 12.5,
          gpsDistance: 112.5,
          odometerDistance: 100.0,
          submittedAt: now,
        );

        final json = request.toJson();

        expect(json['visitId'], 'visit-123');
        expect(json['variance'], 12.5);
        expect(json['gpsDistance'], 112.5);
        expect(json['odometerDistance'], 100.0);
        expect(json['submittedAt'], now.toIso8601String());
      });

      test('round-trip: toJson then fromJson produces equivalent request', () {
        final now = DateTime.now();
        final originalRequest = BiVerificationRequest(
          visitId: 'visit-123',
          variance: 12.5,
          gpsDistance: 112.5,
          odometerDistance: 100.0,
          submittedAt: now,
        );

        final json = originalRequest.toJson();
        final restoredRequest = BiVerificationRequest.fromJson(json);

        expect(restoredRequest.visitId, originalRequest.visitId);
        expect(restoredRequest.variance, originalRequest.variance);
        expect(restoredRequest.gpsDistance, originalRequest.gpsDistance);
        expect(restoredRequest.odometerDistance, originalRequest.odometerDistance);
        expect(restoredRequest.submittedAt, originalRequest.submittedAt);
      });

      test('equality operator works correctly', () {
        final now = DateTime.now();
        final request1 = BiVerificationRequest(
          visitId: 'visit-123',
          variance: 12.5,
          gpsDistance: 112.5,
          odometerDistance: 100.0,
          submittedAt: now,
        );
        final request2 = BiVerificationRequest(
          visitId: 'visit-123',
          variance: 12.5,
          gpsDistance: 112.5,
          odometerDistance: 100.0,
          submittedAt: now,
        );

        expect(request1, request2);
      });
    });

    group('BiVerificationOutcome', () {
      test('constructs valid outcome for approved visit', () {
        final now = DateTime.now();
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: 50.0,
          status: 'approved',
          verifiedAt: now,
        );

        expect(outcome.visitId, 'visit-123');
        expect(outcome.autoApproved, true);
        expect(outcome.reimbursementAmount, 50.0);
        expect(outcome.status, 'approved');
        expect(outcome.rejectionReason, null);
        expect(outcome.verifiedAt, now);
      });

      test('constructs valid outcome for rejected visit', () {
        final now = DateTime.now();
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: false,
          status: 'rejected',
          rejectionReason: 'Variance too high',
          verifiedAt: now,
        );

        expect(outcome.visitId, 'visit-123');
        expect(outcome.autoApproved, false);
        expect(outcome.reimbursementAmount, null);
        expect(outcome.status, 'rejected');
        expect(outcome.rejectionReason, 'Variance too high');
      });

      test('constructs valid outcome for pending review', () {
        final now = DateTime.now();
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: false,
          status: 'pending_review',
          verifiedAt: now,
        );

        expect(outcome.status, 'pending_review');
        expect(outcome.isValid, true);
      });

      test('validates outcome with valid status', () {
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          status: 'approved',
          verifiedAt: DateTime.now(),
        );

        expect(outcome.isValid, true);
      });

      test('rejects outcome with invalid status', () {
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          status: 'invalid_status',
          verifiedAt: DateTime.now(),
        );

        expect(outcome.isValid, false);
      });

      test('rejects outcome with empty visit ID', () {
        final outcome = BiVerificationOutcome(
          visitId: '',
          autoApproved: true,
          status: 'approved',
          verifiedAt: DateTime.now(),
        );

        expect(outcome.isValid, false);
      });

      test('rejects outcome with negative reimbursement', () {
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: -10.0,
          status: 'approved',
          verifiedAt: DateTime.now(),
        );

        expect(outcome.isValid, false);
      });

      test('rejects outcome with future timestamp', () {
        final futureTime = DateTime.now().add(Duration(seconds: 10));
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          status: 'approved',
          verifiedAt: futureTime,
        );

        expect(outcome.isValid, false);
      });

      test('allows outcome with timestamp within 5 second tolerance', () {
        final almostFutureTime = DateTime.now().add(Duration(seconds: 3));
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          status: 'approved',
          verifiedAt: almostFutureTime,
        );

        expect(outcome.isValid, true);
      });

      test('toJson produces valid JSON', () {
        final now = DateTime.now();
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: 50.0,
          status: 'approved',
          verifiedAt: now,
        );

        final json = outcome.toJson();

        expect(json['visitId'], 'visit-123');
        expect(json['autoApproved'], true);
        expect(json['reimbursementAmount'], 50.0);
        expect(json['status'], 'approved');
        expect(json['verifiedAt'], now.toIso8601String());
      });

      test('round-trip: toJson then fromJson produces equivalent outcome', () {
        final now = DateTime.now();
        final originalOutcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: 50.0,
          status: 'approved',
          rejectionReason: null,
          verifiedAt: now,
        );

        final json = originalOutcome.toJson();
        final restoredOutcome = BiVerificationOutcome.fromJson(json);

        expect(restoredOutcome.visitId, originalOutcome.visitId);
        expect(restoredOutcome.autoApproved, originalOutcome.autoApproved);
        expect(restoredOutcome.reimbursementAmount, originalOutcome.reimbursementAmount);
        expect(restoredOutcome.status, originalOutcome.status);
        expect(restoredOutcome.rejectionReason, originalOutcome.rejectionReason);
      });

      test('equality operator works correctly', () {
        final now = DateTime.now();
        final outcome1 = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: 50.0,
          status: 'approved',
          verifiedAt: now,
        );
        final outcome2 = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: 50.0,
          status: 'approved',
          verifiedAt: now,
        );

        expect(outcome1, outcome2);
      });
    });

    group('VerificationStatus', () {
      test('constructs valid status for approved visit', () {
        final now = DateTime.now();
        final verifiedAt = now.subtract(Duration(hours: 1));
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          reimbursementAmount: 50.0,
          verifiedAt: verifiedAt,
          queriedAt: now,
        );

        expect(status.visitId, 'visit-123');
        expect(status.status, 'approved');
        expect(status.reimbursementAmount, 50.0);
        expect(status.verifiedAt, verifiedAt);
        expect(status.queriedAt, now);
      });

      test('constructs valid status for not found visit', () {
        final now = DateTime.now();
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'not_found',
          queriedAt: now,
        );

        expect(status.status, 'not_found');
        expect(status.reimbursementAmount, null);
        expect(status.verifiedAt, null);
      });

      test('validates status with valid status value', () {
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          queriedAt: DateTime.now(),
        );

        expect(status.isValid, true);
      });

      test('rejects status with invalid status value', () {
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'invalid_status',
          queriedAt: DateTime.now(),
        );

        expect(status.isValid, false);
      });

      test('rejects status with empty visit ID', () {
        final status = VerificationStatus(
          visitId: '',
          status: 'approved',
          queriedAt: DateTime.now(),
        );

        expect(status.isValid, false);
      });

      test('rejects status with negative reimbursement', () {
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          reimbursementAmount: -10.0,
          queriedAt: DateTime.now(),
        );

        expect(status.isValid, false);
      });

      test('rejects status with future queriedAt timestamp', () {
        final futureTime = DateTime.now().add(Duration(seconds: 10));
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          queriedAt: futureTime,
        );

        expect(status.isValid, false);
      });

      test('rejects status with future verifiedAt timestamp', () {
        final now = DateTime.now();
        final futureTime = now.add(Duration(seconds: 10));
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          verifiedAt: futureTime,
          queriedAt: now,
        );

        expect(status.isValid, false);
      });

      test('toJson produces valid JSON', () {
        final now = DateTime.now();
        final verifiedAt = now.subtract(Duration(hours: 1));
        final status = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          reimbursementAmount: 50.0,
          verifiedAt: verifiedAt,
          queriedAt: now,
        );

        final json = status.toJson();

        expect(json['visitId'], 'visit-123');
        expect(json['status'], 'approved');
        expect(json['reimbursementAmount'], 50.0);
        expect(json['verifiedAt'], verifiedAt.toIso8601String());
        expect(json['queriedAt'], now.toIso8601String());
      });

      test('round-trip: toJson then fromJson produces equivalent status', () {
        final now = DateTime.now();
        final verifiedAt = now.subtract(Duration(hours: 1));
        final originalStatus = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          reimbursementAmount: 50.0,
          rejectionReason: null,
          verifiedAt: verifiedAt,
          queriedAt: now,
        );

        final json = originalStatus.toJson();
        final restoredStatus = VerificationStatus.fromJson(json);

        expect(restoredStatus.visitId, originalStatus.visitId);
        expect(restoredStatus.status, originalStatus.status);
        expect(restoredStatus.reimbursementAmount, originalStatus.reimbursementAmount);
        expect(restoredStatus.rejectionReason, originalStatus.rejectionReason);
      });

      test('equality operator works correctly', () {
        final now = DateTime.now();
        final verifiedAt = now.subtract(Duration(hours: 1));
        final status1 = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          reimbursementAmount: 50.0,
          verifiedAt: verifiedAt,
          queriedAt: now,
        );
        final status2 = VerificationStatus(
          visitId: 'visit-123',
          status: 'approved',
          reimbursementAmount: 50.0,
          verifiedAt: verifiedAt,
          queriedAt: now,
        );

        expect(status1, status2);
      });
    });

    group('Edge Cases', () {
      test('handles very small variance (0.001%)', () {
        final variance = service.calculateVariance(
          gpsDistance: 100.001,
          odometerDistance: 100.0,
        );
        expect(variance, closeTo(0.001, 0.0001));
      });

      test('handles very large variance (1000%)', () {
        final variance = service.calculateVariance(
          gpsDistance: 1100.0,
          odometerDistance: 100.0,
        );
        expect(variance, 1000.0);
      });

      test('handles zero reimbursement amount', () {
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: 0.0,
          status: 'approved',
          verifiedAt: DateTime.now(),
        );

        expect(outcome.reimbursementAmount, 0.0);
        expect(outcome.isValid, true);
      });

      test('handles very large reimbursement amount', () {
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          reimbursementAmount: 999999.99,
          status: 'approved',
          verifiedAt: DateTime.now(),
        );

        expect(outcome.reimbursementAmount, 999999.99);
        expect(outcome.isValid, true);
      });

      test('handles long visit ID', () {
        final longId = 'visit-' + 'x' * 1000;
        final outcome = BiVerificationOutcome(
          visitId: longId,
          autoApproved: true,
          status: 'approved',
          verifiedAt: DateTime.now(),
        );

        expect(outcome.visitId, longId);
        expect(outcome.isValid, true);
      });

      test('handles long rejection reason', () {
        final longReason = 'Reason: ' + 'x' * 1000;
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: false,
          status: 'rejected',
          rejectionReason: longReason,
          verifiedAt: DateTime.now(),
        );

        expect(outcome.rejectionReason, longReason);
        expect(outcome.isValid, true);
      });

      test('handles old verification timestamp (365 days ago)', () {
        final oldTime = DateTime.now().subtract(Duration(days: 365));
        final outcome = BiVerificationOutcome(
          visitId: 'visit-123',
          autoApproved: true,
          status: 'approved',
          verifiedAt: oldTime,
        );

        expect(outcome.verifiedAt.year, oldTime.year);
        expect(outcome.isValid, true);
      });
    });

    group('Variance Calculation Properties', () {
      test('variance is always non-negative', () {
        final testCases = [
          [100.0, 100.0],
          [120.0, 100.0],
          [80.0, 100.0],
          [0.0, 100.0],
          [200.0, 100.0],
        ];

        for (final testCase in testCases) {
          final variance = service.calculateVariance(
            gpsDistance: testCase[0],
            odometerDistance: testCase[1],
          );
          expect(variance >= 0, true,
              reason: 'Variance should be non-negative for GPS=${testCase[0]}, Odometer=${testCase[1]}');
        }
      });

      test('variance is symmetric (absolute difference)', () {
        final variance1 = service.calculateVariance(
          gpsDistance: 120.0,
          odometerDistance: 100.0,
        );
        final variance2 = service.calculateVariance(
          gpsDistance: 80.0,
          odometerDistance: 100.0,
        );
        expect(variance1, variance2);
      });

      test('variance is zero when distances are equal', () {
        final testDistances = [0.0, 50.0, 100.0, 250.0, 500.0];

        for (final distance in testDistances) {
          final variance = service.calculateVariance(
            gpsDistance: distance,
            odometerDistance: distance,
          );
          expect(variance, 0.0,
              reason: 'Variance should be zero for equal distances: $distance');
        }
      });

      test('variance calculation is deterministic', () {
        final variance1 = service.calculateVariance(
          gpsDistance: 115.0,
          odometerDistance: 100.0,
        );
        final variance2 = service.calculateVariance(
          gpsDistance: 115.0,
          odometerDistance: 100.0,
        );
        final variance3 = service.calculateVariance(
          gpsDistance: 115.0,
          odometerDistance: 100.0,
        );

        expect(variance1, variance2);
        expect(variance2, variance3);
      });
    });

    group('Threshold Decision Properties', () {
      test('variance at threshold is acceptable', () {
        final thresholds = [0.0, 5.0, 10.0, 15.0, 20.0, 50.0, 100.0];

        for (final threshold in thresholds) {
          final acceptable = service.isVarianceAcceptable(
            variance: threshold,
            threshold: threshold,
          );
          expect(acceptable, true,
              reason: 'Variance at threshold ($threshold) should be acceptable');
        }
      });

      test('variance below threshold is acceptable', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 14.9,
          threshold: 15.0,
        );
        expect(acceptable, true);
      });

      test('variance above threshold is not acceptable', () {
        final acceptable = service.isVarianceAcceptable(
          variance: 15.1,
          threshold: 15.0,
        );
        expect(acceptable, false);
      });

      test('threshold decision is deterministic', () {
        final result1 = service.isVarianceAcceptable(
          variance: 12.5,
          threshold: 15.0,
        );
        final result2 = service.isVarianceAcceptable(
          variance: 12.5,
          threshold: 15.0,
        );
        final result3 = service.isVarianceAcceptable(
          variance: 12.5,
          threshold: 15.0,
        );

        expect(result1, result2);
        expect(result2, result3);
      });
    });
  });
}
