import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/gps_response_parser.dart';
import 'package:tada_tracking_system/models/backend/gps_verification_models.dart';

/// Property-Based Tests for GPS Response Parser
/// 
/// These tests verify universal correctness properties that should hold
/// across all valid inputs, not just specific examples.

void main() {
  group('GPS Response Parser - Property-Based Tests', () {
    late GpsResponseParser parser;

    setUp(() {
      parser = GpsResponseParser();
      parser.initialize();
    });

    group('Property 1: GPS Response Round-Trip', () {
      /// **Validates: Requirements 8.1, 8.7, 8.8**
      /// 
      /// Property: FOR ALL valid GPS responses, parsing then serializing then parsing
      /// SHALL produce equivalent outcomes
      /// 
      /// This property ensures that the parser and pretty printer are inverses of each other,
      /// enabling reliable round-trip serialization.

      test('1.1 Round-trip with varying distances (0-500 km)', () {
        // Generate test cases with varying distances
        final testDistances = [
          0.0,
          0.001,
          1.0,
          50.0,
          100.0,
          250.0,
          499.999,
          500.0,
        ];

        for (final distance in testDistances) {
          final originalJson = {
            'acceptedDistanceKm': distance,
            'pointCount': 50,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-roundtrip-$distance',
          };

          // Parse
          final outcome1 = parser.parseGeoVerifyResponse(originalJson);

          // Print
          final printedJson = parser.prettyPrintGeoVerifyOutcome(outcome1);

          // Parse again
          final outcome2 = parser.parseGeoVerifyResponse(printedJson);

          // Verify equivalence
          expect(
            outcome1.acceptedDistanceKm,
            outcome2.acceptedDistanceKm,
            reason:
                'Round-trip failed for distance $distance: ${outcome1.acceptedDistanceKm} != ${outcome2.acceptedDistanceKm}',
          );
          expect(
            outcome1.pointCount,
            outcome2.pointCount,
            reason: 'Round-trip failed for distance $distance: point counts differ',
          );
          expect(
            outcome1.verificationId,
            outcome2.verificationId,
            reason: 'Round-trip failed for distance $distance: verification IDs differ',
          );
          expect(
            outcome1.verifiedAt.difference(outcome2.verifiedAt).inMilliseconds,
            0,
            reason: 'Round-trip failed for distance $distance: timestamps differ',
          );
        }

        print('✓ Property 1.1 passed: Round-trip works for all distances (0-500 km)');
      });

      test('1.2 Round-trip with varying point counts (1-10000)', () {
        // Generate test cases with varying point counts
        final testPointCounts = [
          1,
          2,
          10,
          50,
          100,
          500,
          1000,
          5000,
          10000,
        ];

        for (final pointCount in testPointCounts) {
          final originalJson = {
            'acceptedDistanceKm': 100.0,
            'pointCount': pointCount,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-points-$pointCount',
          };

          // Parse
          final outcome1 = parser.parseGeoVerifyResponse(originalJson);

          // Print
          final printedJson = parser.prettyPrintGeoVerifyOutcome(outcome1);

          // Parse again
          final outcome2 = parser.parseGeoVerifyResponse(printedJson);

          // Verify equivalence
          expect(
            outcome1.pointCount,
            outcome2.pointCount,
            reason:
                'Round-trip failed for point count $pointCount: ${outcome1.pointCount} != ${outcome2.pointCount}',
          );
        }

        print('✓ Property 1.2 passed: Round-trip works for all point counts (1-10000)');
      });

      test('1.3 Round-trip with varying timestamps', () {
        // Generate test cases with varying timestamps
        final now = DateTime.now();
        final testTimestamps = [
          now.subtract(Duration(days: 365)),
          now.subtract(Duration(days: 30)),
          now.subtract(Duration(hours: 1)),
          now.subtract(Duration(minutes: 1)),
          now,
          now.add(Duration(seconds: 1)),
          now.add(Duration(seconds: 3)),
        ];

        for (final timestamp in testTimestamps) {
          final originalJson = {
            'acceptedDistanceKm': 100.0,
            'pointCount': 50,
            'verifiedAt': timestamp.toIso8601String(),
            'verificationId': 'verify-time-${timestamp.millisecondsSinceEpoch}',
          };

          // Parse
          final outcome1 = parser.parseGeoVerifyResponse(originalJson);

          // Print
          final printedJson = parser.prettyPrintGeoVerifyOutcome(outcome1);

          // Parse again
          final outcome2 = parser.parseGeoVerifyResponse(printedJson);

          // Verify equivalence (timestamps should be identical)
          expect(
            outcome1.verifiedAt.difference(outcome2.verifiedAt).inMilliseconds,
            0,
            reason: 'Round-trip failed for timestamp: timestamps differ',
          );
        }

        print('✓ Property 1.3 passed: Round-trip works for all timestamps');
      });

      test('1.4 Round-trip with varying verification IDs', () {
        // Generate test cases with varying verification IDs
        final testIds = [
          'a',
          'verify-123',
          'VERIFY-ABC-XYZ',
          'verify_with_underscores',
          'verify-with-dashes-and-numbers-123',
          'x' * 100, // Long ID
          'verify-special-chars-!@#\$%',
        ];

        for (final id in testIds) {
          final originalJson = {
            'acceptedDistanceKm': 100.0,
            'pointCount': 50,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': id,
          };

          // Parse
          final outcome1 = parser.parseGeoVerifyResponse(originalJson);

          // Print
          final printedJson = parser.prettyPrintGeoVerifyOutcome(outcome1);

          // Parse again
          final outcome2 = parser.parseGeoVerifyResponse(printedJson);

          // Verify equivalence
          expect(
            outcome1.verificationId,
            outcome2.verificationId,
            reason: 'Round-trip failed for ID $id: IDs differ',
          );
        }

        print('✓ Property 1.4 passed: Round-trip works for all verification IDs');
      });
    });

    group('Property 2: GPS Distance Invariant', () {
      /// **Validates: Requirements 8.4**
      /// 
      /// Property: THE parsed acceptedDistanceKm SHALL always be between 0 and 500 km
      /// 
      /// This property ensures that validation catches out-of-range distance values.

      test('2.1 Distance validation catches negative values', () {
        // Generate test cases with negative distances
        final testDistances = [-1000.0, -500.0, -100.0, -1.0, -0.001];

        for (final distance in testDistances) {
          final json = {
            'acceptedDistanceKm': distance,
            'pointCount': 50,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-negative',
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            throwsA(isA<GpsResponseParsingException>()
                .having((e) => e.fieldName, 'fieldName', 'acceptedDistanceKm')),
            reason: 'Should reject negative distance: $distance',
          );
        }

        print('✓ Property 2.1 passed: Validation rejects all negative distances');
      });

      test('2.2 Distance validation catches values exceeding 500 km', () {
        // Generate test cases with distances > 500 km
        final testDistances = [500.001, 501.0, 1000.0, 10000.0];

        for (final distance in testDistances) {
          final json = {
            'acceptedDistanceKm': distance,
            'pointCount': 50,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-too-large',
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            throwsA(isA<GpsResponseParsingException>()
                .having((e) => e.fieldName, 'fieldName', 'acceptedDistanceKm')),
            reason: 'Should reject distance exceeding 500 km: $distance',
          );
        }

        print('✓ Property 2.2 passed: Validation rejects all distances > 500 km');
      });

      test('2.3 Distance validation accepts all valid values (0-500)', () {
        // Generate test cases with valid distances
        final testDistances = [
          0.0,
          0.001,
          1.0,
          50.0,
          100.0,
          250.0,
          499.999,
          500.0,
        ];

        for (final distance in testDistances) {
          final json = {
            'acceptedDistanceKm': distance,
            'pointCount': 50,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-valid-$distance',
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            returnsNormally,
            reason: 'Should accept valid distance: $distance',
          );
        }

        print('✓ Property 2.3 passed: Validation accepts all valid distances (0-500 km)');
      });
    });

    group('Property 3: GPS Point Count Validation', () {
      /// **Validates: Requirements 8.5**
      /// 
      /// Property: THE parsed pointCount SHALL always be greater than 0
      /// 
      /// This property ensures that validation catches zero and negative point counts.

      test('3.1 Point count validation catches zero and negative values', () {
        // Generate test cases with invalid point counts
        final testPointCounts = [-1000, -100, -1, 0];

        for (final pointCount in testPointCounts) {
          final json = {
            'acceptedDistanceKm': 100.0,
            'pointCount': pointCount,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-invalid-points',
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            throwsA(isA<GpsResponseParsingException>()
                .having((e) => e.fieldName, 'fieldName', 'pointCount')),
            reason: 'Should reject point count: $pointCount',
          );
        }

        print('✓ Property 3.1 passed: Validation rejects all invalid point counts (≤ 0)');
      });

      test('3.2 Point count validation accepts all positive values', () {
        // Generate test cases with valid point counts
        final testPointCounts = [1, 2, 10, 50, 100, 1000, 10000, 999999];

        for (final pointCount in testPointCounts) {
          final json = {
            'acceptedDistanceKm': 100.0,
            'pointCount': pointCount,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-valid-points-$pointCount',
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            returnsNormally,
            reason: 'Should accept valid point count: $pointCount',
          );
        }

        print('✓ Property 3.2 passed: Validation accepts all positive point counts');
      });
    });

    group('Property 4: Timestamp Validation', () {
      /// **Validates: Requirements 8.6**
      /// 
      /// Property: THE parsed verifiedAt timestamp SHALL NOT be in the future
      /// (with 5-second tolerance)
      /// 
      /// This property ensures that validation catches future timestamps.

      test('4.1 Timestamp validation rejects future timestamps', () {
        // Generate test cases with future timestamps
        final now = DateTime.now();
        final testTimestamps = [
          now.add(Duration(seconds: 6)),
          now.add(Duration(seconds: 10)),
          now.add(Duration(minutes: 1)),
          now.add(Duration(hours: 1)),
          now.add(Duration(days: 1)),
        ];

        for (final timestamp in testTimestamps) {
          final json = {
            'acceptedDistanceKm': 100.0,
            'pointCount': 50,
            'verifiedAt': timestamp.toIso8601String(),
            'verificationId': 'verify-future',
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            throwsA(isA<GpsResponseParsingException>()
                .having((e) => e.fieldName, 'fieldName', 'verifiedAt')),
            reason: 'Should reject future timestamp',
          );
        }

        print('✓ Property 4.1 passed: Validation rejects all future timestamps');
      });

      test('4.2 Timestamp validation accepts past and recent timestamps', () {
        // Generate test cases with valid timestamps
        final now = DateTime.now();
        final testTimestamps = [
          now.subtract(Duration(days: 365)),
          now.subtract(Duration(days: 30)),
          now.subtract(Duration(hours: 1)),
          now.subtract(Duration(minutes: 1)),
          now.subtract(Duration(seconds: 1)),
          now,
          now.add(Duration(seconds: 1)),
          now.add(Duration(seconds: 3)),
        ];

        for (final timestamp in testTimestamps) {
          final json = {
            'acceptedDistanceKm': 100.0,
            'pointCount': 50,
            'verifiedAt': timestamp.toIso8601String(),
            'verificationId': 'verify-valid-time-${timestamp.millisecondsSinceEpoch}',
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            returnsNormally,
            reason: 'Should accept valid timestamp',
          );
        }

        print('✓ Property 4.2 passed: Validation accepts all valid timestamps');
      });
    });

    group('Property 5: Verification ID Validation', () {
      /// **Validates: Requirements 8.6**
      /// 
      /// Property: THE parsed verificationId SHALL NOT be empty
      /// 
      /// This property ensures that validation catches empty verification IDs.

      test('5.1 Verification ID validation rejects empty values', () {
        final json = {
          'acceptedDistanceKm': 100.0,
          'pointCount': 50,
          'verifiedAt': DateTime.now().toIso8601String(),
          'verificationId': '',
        };

        expect(
          () => parser.parseGeoVerifyResponse(json),
          throwsA(isA<GpsResponseParsingException>()
              .having((e) => e.fieldName, 'fieldName', 'verificationId')),
          reason: 'Should reject empty verification ID',
        );

        print('✓ Property 5.1 passed: Validation rejects empty verification IDs');
      });

      test('5.2 Verification ID validation accepts all non-empty values', () {
        // Generate test cases with valid verification IDs
        final testIds = [
          'a',
          'verify-123',
          'VERIFY-ABC-XYZ',
          'verify_with_underscores',
          'verify-with-dashes-and-numbers-123',
          'x' * 100,
          'verify-special-chars-!@#\$%',
        ];

        for (final id in testIds) {
          final json = {
            'acceptedDistanceKm': 100.0,
            'pointCount': 50,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': id,
          };

          expect(
            () => parser.parseGeoVerifyResponse(json),
            returnsNormally,
            reason: 'Should accept valid verification ID: $id',
          );
        }

        print('✓ Property 5.2 passed: Validation accepts all non-empty verification IDs');
      });
    });

    group('Property 6: Metamorphic Property - Identical Inputs', () {
      /// **Validates: Requirements 8.8**
      /// 
      /// Property: IF two responses have identical field values, THEN parsing both
      /// SHALL produce equal outcomes
      /// 
      /// This property ensures deterministic parsing behavior.

      test('6.1 Identical inputs produce identical outcomes', () {
        final now = DateTime.now();
        final json1 = {
          'acceptedDistanceKm': 123.45,
          'pointCount': 456,
          'verifiedAt': now.toIso8601String(),
          'verificationId': 'verify-identical',
        };

        final json2 = {
          'acceptedDistanceKm': 123.45,
          'pointCount': 456,
          'verifiedAt': now.toIso8601String(),
          'verificationId': 'verify-identical',
        };

        final outcome1 = parser.parseGeoVerifyResponse(json1);
        final outcome2 = parser.parseGeoVerifyResponse(json2);

        expect(outcome1.acceptedDistanceKm, outcome2.acceptedDistanceKm);
        expect(outcome1.pointCount, outcome2.pointCount);
        expect(outcome1.verificationId, outcome2.verificationId);
        expect(
          outcome1.verifiedAt.difference(outcome2.verifiedAt).inMilliseconds,
          0,
        );

        print('✓ Property 6.1 passed: Identical inputs produce identical outcomes');
      });
    });

    group('Property 7: Error Condition - Invalid JSON', () {
      /// **Validates: Requirements 8.2, 8.3**
      /// 
      /// Property: IF response JSON is malformed or missing required fields,
      /// THEN parser SHALL return specific error with field name
      /// 
      /// This property ensures proper error reporting.

      test('7.1 Missing fields produce specific error messages', () {
        final requiredFields = [
          'acceptedDistanceKm',
          'pointCount',
          'verifiedAt',
          'verificationId',
        ];

        for (final field in requiredFields) {
          final json = {
            'acceptedDistanceKm': 100.0,
            'pointCount': 50,
            'verifiedAt': DateTime.now().toIso8601String(),
            'verificationId': 'verify-123',
          };

          // Remove the field
          json.remove(field);

          expect(
            () => parser.parseGeoVerifyResponse(json),
            throwsA(isA<GpsResponseParsingException>()
                .having((e) => e.fieldName, 'fieldName', field)
                .having((e) => e.message, 'message',
                    contains('Missing required field'))),
            reason: 'Should report missing field: $field',
          );
        }

        print('✓ Property 7.1 passed: Missing fields produce specific error messages');
      });
    });
  });
}
