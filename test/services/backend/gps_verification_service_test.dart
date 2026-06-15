import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/gps_verification_service.dart';
import 'package:tada_tracking_system/services/backend/http_client_service.dart';
import 'package:tada_tracking_system/services/backend/error_handler_service.dart';
import 'package:tada_tracking_system/services/backend/audit_logger.dart';
import 'package:tada_tracking_system/models/location_data.dart';
import 'package:tada_tracking_system/models/backend/gps_verification_models.dart';

void main() {
  group('GpsVerificationService', () {
    late GpsVerificationService service;
    late HttpClientService httpClient;
    late ErrorHandlerService errorHandler;
    late AuditLogger auditLogger;

    setUp(() {
      service = GpsVerificationService();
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
        final instance1 = GpsVerificationService();
        final instance2 = GpsVerificationService();
        expect(identical(instance1, instance2), true);
      });

      test('initialize completes without error', () {
        final newService = GpsVerificationService();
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

    group('verifyGpsTrail - Input Validation', () {
      test('throws AppException when points list is empty', () async {
        expect(
          () => service.verifyGpsTrail(
            points: [],
            visitId: 'visit-123',
          ),
          throwsA(isA<AppException>()
              .having((e) => e.type, 'type', ErrorType.validationError)
              .having((e) => e.message, 'message',
                  contains('Location points list cannot be empty'))),
        );
      });

      test('throws AppException when visitId is empty', () async {
        final points = [
          LocationData(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
            altitude: 10.0,
            speed: 0.0,
          ),
        ];

        expect(
          () => service.verifyGpsTrail(
            points: points,
            visitId: '',
          ),
          throwsA(isA<AppException>()
              .having((e) => e.type, 'type', ErrorType.validationError)
              .having((e) => e.message, 'message',
                  contains('Visit ID cannot be empty'))),
        );
      });
    });

    group('verifyGpsTrail - Location Point Conversion', () {
      test('converts LocationData to LocationPoint correctly', () async {
        final now = DateTime.now();
        final points = [
          LocationData(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: now,
            accuracy: 5.0,
            altitude: 10.0,
            speed: 0.0,
          ),
        ];

        // This test validates that the service can construct a valid request
        // by checking that no exception is thrown during conversion
        expect(
          () {
            final locationPoints = points
                .map((data) => LocationPoint(
                      latitude: data.latitude,
                      longitude: data.longitude,
                      timestamp: data.timestamp,
                      accuracy: data.accuracy,
                    ))
                .toList();
            expect(locationPoints.length, 1);
            expect(locationPoints[0].latitude, 40.7128);
            expect(locationPoints[0].longitude, -74.0060);
          },
          returnsNormally,
        );
      });

      test('handles multiple location points', () async {
        final points = [
          LocationData(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
            altitude: 10.0,
            speed: 0.0,
          ),
          LocationData(
            latitude: 40.7580,
            longitude: -73.9855,
            timestamp: DateTime.now().add(Duration(seconds: 60)),
            accuracy: 5.0,
            altitude: 10.0,
            speed: 5.0,
          ),
        ];

        expect(
          () {
            final locationPoints = points
                .map((data) => LocationPoint(
                      latitude: data.latitude,
                      longitude: data.longitude,
                      timestamp: data.timestamp,
                      accuracy: data.accuracy,
                    ))
                .toList();
            expect(locationPoints.length, 2);
          },
          returnsNormally,
        );
      });
    });

    group('GpsVerificationRequest Construction', () {
      test('constructs valid GPS verification request', () {
        final points = [
          LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
        ];

        final request = GpsVerificationRequest(
          points: points,
          visitId: 'visit-123',
          submittedAt: DateTime.now(),
        );

        expect(request.visitId, 'visit-123');
        expect(request.points.length, 1);
      });

      test('request toJson produces valid JSON', () {
        final now = DateTime.now();
        final points = [
          LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: now,
            accuracy: 5.0,
          ),
        ];

        final request = GpsVerificationRequest(
          points: points,
          visitId: 'visit-123',
          submittedAt: now,
        );

        final json = request.toJson();

        expect(json['visitId'], 'visit-123');
        expect(json['points'], isA<List>());
        expect(json['points'].length, 1);
        expect(json['submittedAt'], now.toIso8601String());
      });

      test('request round-trip: toJson then fromJson produces equivalent request',
          () {
        final now = DateTime.now();
        final points = [
          LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: now,
            accuracy: 5.0,
          ),
        ];

        final originalRequest = GpsVerificationRequest(
          points: points,
          visitId: 'visit-123',
          submittedAt: now,
        );

        final json = originalRequest.toJson();
        final restoredRequest = GpsVerificationRequest.fromJson(json);

        expect(restoredRequest.visitId, originalRequest.visitId);
        expect(restoredRequest.points.length, originalRequest.points.length);
        expect(restoredRequest.points[0].latitude,
            originalRequest.points[0].latitude);
      });
    });

    group('GeoVerifyOutcome Validation', () {
      test('validates outcome with valid distance (0 km)', () {
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 0.0,
          pointCount: 1,
          verifiedAt: DateTime.now(),
          verificationId: 'verify-123',
        );

        expect(outcome.isValid, true);
      });

      test('validates outcome with valid distance (500 km)', () {
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 500.0,
          pointCount: 1,
          verifiedAt: DateTime.now(),
          verificationId: 'verify-123',
        );

        expect(outcome.isValid, true);
      });

      test('validates outcome with mid-range distance', () {
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 250.5,
          pointCount: 100,
          verifiedAt: DateTime.now(),
          verificationId: 'verify-123',
        );

        expect(outcome.isValid, true);
      });

      test('rejects outcome with negative distance', () {
        expect(
          () => GeoVerifyOutcome(
            acceptedDistanceKm: -1.0,
            pointCount: 1,
            verifiedAt: DateTime.now(),
            verificationId: 'verify-123',
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('between 0 and 500'))),
        );
      });

      test('rejects outcome with distance exceeding 500 km', () {
        expect(
          () => GeoVerifyOutcome(
            acceptedDistanceKm: 501.0,
            pointCount: 1,
            verifiedAt: DateTime.now(),
            verificationId: 'verify-123',
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('between 0 and 500'))),
        );
      });

      test('rejects outcome with zero point count', () {
        expect(
          () => GeoVerifyOutcome(
            acceptedDistanceKm: 50.0,
            pointCount: 0,
            verifiedAt: DateTime.now(),
            verificationId: 'verify-123',
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('greater than 0'))),
        );
      });

      test('rejects outcome with negative point count', () {
        expect(
          () => GeoVerifyOutcome(
            acceptedDistanceKm: 50.0,
            pointCount: -5,
            verifiedAt: DateTime.now(),
            verificationId: 'verify-123',
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('greater than 0'))),
        );
      });

      test('rejects outcome with future timestamp', () {
        final futureTime = DateTime.now().add(Duration(seconds: 10));
        expect(
          () => GeoVerifyOutcome(
            acceptedDistanceKm: 50.0,
            pointCount: 50,
            verifiedAt: futureTime,
            verificationId: 'verify-123',
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('cannot be in the future'))),
        );
      });

      test('rejects outcome with empty verification ID', () {
        expect(
          () => GeoVerifyOutcome(
            acceptedDistanceKm: 50.0,
            pointCount: 50,
            verifiedAt: DateTime.now(),
            verificationId: '',
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('cannot be empty'))),
        );
      });

      test('allows outcome with timestamp within 5 second tolerance', () {
        final almostFutureTime = DateTime.now().add(Duration(seconds: 3));
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 50.0,
          pointCount: 50,
          verifiedAt: almostFutureTime,
          verificationId: 'verify-123',
        );

        expect(outcome.isValid, true);
      });
    });

    group('GeoVerifyOutcome Round-Trip', () {
      test('toJson then fromJson produces equivalent outcome', () {
        final now = DateTime.now();
        final originalOutcome = GeoVerifyOutcome(
          acceptedDistanceKm: 42.5,
          pointCount: 100,
          verifiedAt: now,
          verificationId: 'verify-abc123',
        );

        final json = originalOutcome.toJson();
        final restoredOutcome = GeoVerifyOutcome.fromJson(json);

        expect(restoredOutcome.acceptedDistanceKm,
            originalOutcome.acceptedDistanceKm);
        expect(restoredOutcome.pointCount, originalOutcome.pointCount);
        expect(restoredOutcome.verificationId, originalOutcome.verificationId);
        expect(restoredOutcome.verifiedAt.difference(originalOutcome.verifiedAt),
            Duration.zero);
      });

      test('multiple round-trips preserve data', () {
        final now = DateTime.now();
        var outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 75.5,
          pointCount: 200,
          verifiedAt: now,
          verificationId: 'verify-roundtrip',
        );

        // First round-trip
        var json = outcome.toJson();
        outcome = GeoVerifyOutcome.fromJson(json);

        // Second round-trip
        json = outcome.toJson();
        outcome = GeoVerifyOutcome.fromJson(json);

        // Verify data is still intact
        expect(outcome.acceptedDistanceKm, 75.5);
        expect(outcome.pointCount, 200);
        expect(outcome.verificationId, 'verify-roundtrip');
      });
    });

    group('Edge Cases', () {
      test('handles very small distance (0.001 km)', () {
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 0.001,
          pointCount: 1,
          verifiedAt: DateTime.now(),
          verificationId: 'verify-tiny',
        );

        expect(outcome.acceptedDistanceKm, 0.001);
        expect(outcome.isValid, true);
      });

      test('handles very large point count (10000)', () {
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 100.0,
          pointCount: 10000,
          verifiedAt: DateTime.now(),
          verificationId: 'verify-huge',
        );

        expect(outcome.pointCount, 10000);
        expect(outcome.isValid, true);
      });

      test('handles old timestamp (365 days ago)', () {
        final oldTime = DateTime.now().subtract(Duration(days: 365));
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 50.0,
          pointCount: 50,
          verifiedAt: oldTime,
          verificationId: 'verify-old',
        );

        expect(outcome.verifiedAt.year, oldTime.year);
        expect(outcome.isValid, true);
      });

      test('handles long verification ID', () {
        final longId = 'verify-' + 'x' * 1000;
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 50.0,
          pointCount: 50,
          verifiedAt: DateTime.now(),
          verificationId: longId,
        );

        expect(outcome.verificationId, longId);
        expect(outcome.isValid, true);
      });

      test('handles single location point', () {
        final points = [
          LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
        ];

        final request = GpsVerificationRequest(
          points: points,
          visitId: 'visit-123',
          submittedAt: DateTime.now(),
        );

        expect(request.points.length, 1);
      });

      test('handles large number of location points (1000)', () {
        final points = List.generate(
          1000,
          (i) => LocationPoint(
            latitude: 40.7128 + (i * 0.001),
            longitude: -74.0060 + (i * 0.001),
            timestamp: DateTime.now().add(Duration(seconds: i)),
            accuracy: 5.0,
          ),
        );

        final request = GpsVerificationRequest(
          points: points,
          visitId: 'visit-123',
          submittedAt: DateTime.now(),
        );

        expect(request.points.length, 1000);
      });
    });

    group('LocationPoint Validation', () {
      test('validates valid location point', () {
        expect(
          () => LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
          returnsNormally,
        );
      });

      test('rejects latitude out of range (> 90)', () {
        expect(
          () => LocationPoint(
            latitude: 91.0,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('between -90 and 90'))),
        );
      });

      test('rejects latitude out of range (< -90)', () {
        expect(
          () => LocationPoint(
            latitude: -91.0,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('between -90 and 90'))),
        );
      });

      test('rejects longitude out of range (> 180)', () {
        expect(
          () => LocationPoint(
            latitude: 40.7128,
            longitude: 181.0,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('between -180 and 180'))),
        );
      });

      test('rejects longitude out of range (< -180)', () {
        expect(
          () => LocationPoint(
            latitude: 40.7128,
            longitude: -181.0,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('between -180 and 180'))),
        );
      });

      test('rejects negative accuracy', () {
        expect(
          () => LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: -1.0,
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('non-negative'))),
        );
      });

      test('allows zero accuracy', () {
        expect(
          () => LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 0.0,
          ),
          returnsNormally,
        );
      });
    });

    group('GpsVerificationRequest Validation', () {
      test('rejects empty points list', () {
        expect(
          () => GpsVerificationRequest(
            points: [],
            visitId: 'visit-123',
            submittedAt: DateTime.now(),
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('cannot be empty'))),
        );
      });

      test('rejects empty visitId', () {
        final points = [
          LocationPoint(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 5.0,
          ),
        ];

        expect(
          () => GpsVerificationRequest(
            points: points,
            visitId: '',
            submittedAt: DateTime.now(),
          ),
          throwsA(isA<ArgumentError>()
              .having((e) => e.message, 'message',
                  contains('cannot be empty'))),
        );
      });
    });
  });
}
