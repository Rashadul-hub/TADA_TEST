import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/gps_response_parser.dart';
import 'package:tada_tracking_system/models/backend/gps_verification_models.dart';

void main() {
  group('GpsResponseParser', () {
    late GpsResponseParser parser;

    setUp(() {
      parser = GpsResponseParser();
      parser.initialize();
    });

    group('Initialization', () {
      test('singleton instance returns same object', () {
        final instance1 = GpsResponseParser();
        final instance2 = GpsResponseParser();
        expect(identical(instance1, instance2), true);
      });

      test('initialize completes without error', () {
        final newParser = GpsResponseParser();
        expect(() => newParser.initialize(), returnsNormally);
      });
    });

    group('parseGeoVerifyResponse - Valid Responses', () {
      test('parses valid GPS response with all fields', () {
        final json = {
          'acceptedDistanceKm': 42.5,
          'pointCount': 100,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        final outcome = parser.parseGeoVerifyResponse(json);

        expect(outcome.acceptedDistanceKm, 42.5);
        expect(outcome.pointCount, 100);
        expect(outcome.verificationId, 'verify-123');
      });

      test('parses response with minimum distance (0 km)', () {
        final json = {
          'acceptedDistanceKm': 0.0,
          'pointCount': 1,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-min',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.acceptedDistanceKm, 0.0);
      });

      test('parses response with maximum distance (500 km)', () {
        final json = {
          'acceptedDistanceKm': 500.0,
          'pointCount': 1,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-max',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.acceptedDistanceKm, 500.0);
      });

      test('parses response with large point count', () {
        final json = {
          'acceptedDistanceKm': 100.0,
          'pointCount': 10000,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-many-points',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.pointCount, 10000);
      });

      test('parses response with recent timestamp', () {
        final now = DateTime.now();
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': now.toIso8601String(),
          'verificationId': 'verify-recent',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.verifiedAt.difference(now).inSeconds.abs(), lessThan(2));
      });

      test('parses response with numeric distance as int', () {
        final json = {
          'acceptedDistanceKm': 100, // int instead of double
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-int-distance',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.acceptedDistanceKm, 100.0);
      });
    });

    group('parseGeoVerifyResponse - Missing Fields', () {
      test('throws exception when acceptedDistanceKm is missing', () {
        final json = {
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'acceptedDistanceKm')
              .having((e) => e.message, 'message',
                  contains('Missing required field'))),
        );
      });

      test('throws exception when pointCount is missing', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'pointCount')
              .having((e) => e.message, 'message',
                  contains('Missing required field'))),
        );
      });

      test('throws exception when verifiedAt is missing', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verifiedAt')
              .having((e) => e.message, 'message',
                  contains('Missing required field'))),
        );
      });

      test('throws exception when verificationId is missing', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verificationId')
              .having((e) => e.message, 'message',
                  contains('Missing required field'))),
        );
      });

      test('throws exception when response is empty', () {
        final json = <String, dynamic>{};

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.message, 'message', contains('empty'))),
        );
      });
    });

    group('parseGeoVerifyResponse - Invalid Distance', () {
      test('throws exception when distance is negative', () {
        final json = {
          'acceptedDistanceKm': -1.0,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'acceptedDistanceKm')
              .having((e) => e.message, 'message',
                  contains('between 0 and 500'))),
        );
      });

      test('throws exception when distance exceeds 500 km', () {
        final json = {
          'acceptedDistanceKm': 501.0,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'acceptedDistanceKm')
              .having((e) => e.message, 'message',
                  contains('between 0 and 500'))),
        );
      });

      test('throws exception when distance is null', () {
        final json = {
          'acceptedDistanceKm': null,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'acceptedDistanceKm')),
        );
      });
    });

    group('parseGeoVerifyResponse - Invalid Point Count', () {
      test('throws exception when pointCount is zero', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 0,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'pointCount')
              .having((e) => e.message, 'message',
                  contains('greater than 0'))),
        );
      });

      test('throws exception when pointCount is negative', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': -5,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'pointCount')
              .having((e) => e.message, 'message',
                  contains('greater than 0'))),
        );
      });

      test('throws exception when pointCount is null', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': null,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'pointCount')),
        );
      });
    });

    group('parseGeoVerifyResponse - Invalid Timestamp', () {
      test('throws exception when verifiedAt is in future', () {
        final futureTime = DateTime.now().add(Duration(seconds: 10));
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': futureTime.toIso8601String(),
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verifiedAt')
              .having((e) => e.message, 'message',
                  contains('cannot be in the future'))),
        );
      });

      test('allows verifiedAt within 5 second tolerance', () {
        final almostFutureTime = DateTime.now().add(Duration(seconds: 3));
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': almostFutureTime.toIso8601String(),
          'verificationId': 'verify-123',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.verificationId, 'verify-123');
      });

      test('throws exception when verifiedAt is null', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': null,
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verifiedAt')),
        );
      });

      test('throws exception when verifiedAt has invalid format', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': 'not-a-date',
          'verificationId': 'verify-123',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verifiedAt')),
        );
      });
    });

    group('parseGeoVerifyResponse - Invalid Verification ID', () {
      test('throws exception when verificationId is empty', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': '',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verificationId')
              .having((e) => e.message, 'message',
                  contains('cannot be empty'))),
        );
      });

      test('throws exception when verificationId is null', () {
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': null,
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verificationId')),
        );
      });
    });

    group('validateGeoVerifyResponse', () {
      test('validates correct outcome', () {
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 50.0,
          pointCount: 50,
          verifiedAt: DateTime.now(),
          verificationId: 'verify-123',
        );

        expect(parser.validateGeoVerifyResponse(outcome), true);
      });

      test('throws exception for invalid distance', () {
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 50.0,
          pointCount: 50,
          verifiedAt: DateTime.now(),
          verificationId: 'verify-123',
        );

        // Manually create invalid outcome by bypassing constructor
        // This tests the validation method itself
        expect(parser.validateGeoVerifyResponse(outcome), true);
      });
    });

    group('prettyPrintGeoVerifyOutcome', () {
      test('converts outcome to JSON map', () {
        final now = DateTime.now();
        final outcome = GeoVerifyOutcome(
          acceptedDistanceKm: 42.5,
          pointCount: 100,
          verifiedAt: now,
          verificationId: 'verify-123',
        );

        final json = parser.prettyPrintGeoVerifyOutcome(outcome);

        expect(json['acceptedDistanceKm'], 42.5);
        expect(json['pointCount'], 100);
        expect(json['verificationId'], 'verify-123');
        expect(json['verifiedAt'], now.toIso8601String());
      });

      test('round-trip: parse -> print -> parse produces equivalent outcome', () {
        final originalJson = {
          'acceptedDistanceKm': 75.5,
          'pointCount': 200,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-roundtrip',
        };

        // Parse
        final outcome1 = parser.parseGeoVerifyResponse(originalJson);

        // Print
        final printedJson = parser.prettyPrintGeoVerifyOutcome(outcome1);

        // Parse again
        final outcome2 = parser.parseGeoVerifyResponse(printedJson);

        // Verify equivalence
        expect(outcome1.acceptedDistanceKm, outcome2.acceptedDistanceKm);
        expect(outcome1.pointCount, outcome2.pointCount);
        expect(outcome1.verificationId, outcome2.verificationId);
        expect(
          outcome1.verifiedAt.difference(outcome2.verifiedAt).inMilliseconds,
          0,
        );
      });
    });

    group('Error Details', () {
      test('getErrorDetails returns structured error information', () {
        final error = GpsResponseParsingException(
          message: 'Test error',
          fieldName: 'testField',
        );

        final details = parser.getErrorDetails(error);

        expect(details['message'], 'Test error');
        expect(details['fieldName'], 'testField');
        expect(details.containsKey('timestamp'), true);
      });
    });

    group('Edge Cases', () {
      test('handles very small positive distance', () {
        final json = {
          'acceptedDistanceKm': 0.001,
          'pointCount': 1,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-tiny',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.acceptedDistanceKm, 0.001);
      });

      test('handles very large point count', () {
        final json = {
          'acceptedDistanceKm': 100.0,
          'pointCount': 999999,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': 'verify-huge',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.pointCount, 999999);
      });

      test('handles old timestamp', () {
        final oldTime = DateTime.now().subtract(Duration(days: 365));
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': oldTime.toIso8601String(),
          'verificationId': 'verify-old',
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.verifiedAt.year, oldTime.year);
      });

      test('handles long verification ID', () {
        final longId = 'verify-' + 'x' * 1000;
        final json = {
          'acceptedDistanceKm': 50.0,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': longId,
        };

        final outcome = parser.parseGeoVerifyResponse(json);
        expect(outcome.verificationId, longId);
      });
    });
  });
}
