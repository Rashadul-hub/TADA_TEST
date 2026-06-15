import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/models/public_segment_cost.dart';

void main() {
  group('PublicSegmentCost Validation', () {
    group('Amount Validation', () {
      test('should accept positive amounts', () {
        expect(PublicSegmentCost.isValidAmount(0.01), true);
        expect(PublicSegmentCost.isValidAmount(1.0), true);
        expect(PublicSegmentCost.isValidAmount(100.50), true);
        expect(PublicSegmentCost.isValidAmount(999999.99), true);
      });

      test('should reject zero amount', () {
        expect(PublicSegmentCost.isValidAmount(0.0), false);
      });

      test('should reject negative amounts', () {
        expect(PublicSegmentCost.isValidAmount(-1.0), false);
        expect(PublicSegmentCost.isValidAmount(-100.50), false);
      });

      test('should reject null amount', () {
        expect(PublicSegmentCost.isValidAmount(null), false);
      });
    });

    group('Description Validation', () {
      test('should accept non-empty descriptions', () {
        expect(PublicSegmentCost.isValidDescription('Bus fare'), true);
        expect(PublicSegmentCost.isValidDescription('Rickshaw'), true);
        expect(PublicSegmentCost.isValidDescription('CNG auto'), true);
        expect(PublicSegmentCost.isValidDescription('a'), true);
      });

      test('should reject empty string', () {
        expect(PublicSegmentCost.isValidDescription(''), false);
      });

      test('should reject whitespace-only string', () {
        expect(PublicSegmentCost.isValidDescription('   '), false);
        expect(PublicSegmentCost.isValidDescription('\t'), false);
        expect(PublicSegmentCost.isValidDescription('\n'), false);
      });

      test('should reject null description', () {
        expect(PublicSegmentCost.isValidDescription(null), false);
      });

      test('should accept description with leading/trailing whitespace after trim', () {
        expect(PublicSegmentCost.isValidDescription('  Bus fare  '), true);
      });
    });
  });
}
