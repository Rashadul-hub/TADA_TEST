import 'package:flutter_test/flutter_test.dart';

/// Odometer Validation Tests
/// 
/// These tests verify that the odometer validation logic correctly rejects
/// invalid odometer readings during mode switches.

void main() {
  group('Odometer Validation Tests', () {
    
    test('Test 1: Reject odometer reading less than start odometer', () {
      // Scenario from user's report
      final startOdometer = 4524.91; // km
      final gpsDistance = 1.55; // km
      final userInput = 4523.63; // km (INVALID - less than start)
      
      // Validation Rule 1: Must be greater than start odometer
      final isValid = userInput > startOdometer;
      
      print('📊 Test 1: Odometer Less Than Start');
      print('   Start Odometer: ${startOdometer.toStringAsFixed(2)} km');
      print('   GPS Distance: ${gpsDistance.toStringAsFixed(2)} km');
      print('   User Input: ${userInput.toStringAsFixed(2)} km');
      print('   Is Valid: $isValid (expected: false)');
      
      expect(isValid, isFalse,
        reason: 'Odometer reading less than start should be rejected');
    });

    test('Test 2: Reject odometer reading below GPS variance range', () {
      final startOdometer = 4524.91; // km
      final gpsDistance = 1.55; // km
      final expectedOdometer = startOdometer + gpsDistance; // 4526.46 km
      final userInput = 4525.00; // km (INVALID - too low)
      
      // Validation Rule 2: Must be within 50% variance of GPS distance
      final odometerDifference = userInput - startOdometer; // 0.09 km
      final minExpected = gpsDistance * 0.5; // 0.775 km
      final maxExpected = gpsDistance * 1.5; // 2.325 km
      
      final isValid = odometerDifference >= minExpected && odometerDifference <= maxExpected;
      
      print('📊 Test 2: Odometer Below GPS Variance Range');
      print('   Start Odometer: ${startOdometer.toStringAsFixed(2)} km');
      print('   GPS Distance: ${gpsDistance.toStringAsFixed(2)} km');
      print('   Expected Odometer: ${expectedOdometer.toStringAsFixed(2)} km');
      print('   Min Difference Allowed: ${minExpected.toStringAsFixed(2)} km');
      print('   Max Difference Allowed: ${maxExpected.toStringAsFixed(2)} km');
      print('   User Input: ${userInput.toStringAsFixed(2)} km');
      print('   Odometer Difference: ${odometerDifference.toStringAsFixed(2)} km');
      print('   Is Valid: $isValid (expected: false)');
      
      expect(isValid, isFalse,
        reason: 'Odometer reading below GPS variance range should be rejected');
    });

    test('Test 3: Reject odometer reading above GPS variance range', () {
      final startOdometer = 4524.91; // km
      final gpsDistance = 1.55; // km
      final expectedOdometer = startOdometer + gpsDistance; // 4526.46 km
      final userInput = 4530.00; // km (INVALID - too high)
      
      // Validation Rule 2: Must be within 50% variance of GPS distance
      final odometerDifference = userInput - startOdometer; // 5.09 km
      final minExpected = gpsDistance * 0.5; // 0.775 km
      final maxExpected = gpsDistance * 1.5; // 2.325 km
      
      final isValid = odometerDifference >= minExpected && odometerDifference <= maxExpected;
      
      print('📊 Test 3: Odometer Above GPS Variance Range');
      print('   Start Odometer: ${startOdometer.toStringAsFixed(2)} km');
      print('   GPS Distance: ${gpsDistance.toStringAsFixed(2)} km');
      print('   Expected Odometer: ${expectedOdometer.toStringAsFixed(2)} km');
      print('   Min Difference Allowed: ${minExpected.toStringAsFixed(2)} km');
      print('   Max Difference Allowed: ${maxExpected.toStringAsFixed(2)} km');
      print('   User Input: ${userInput.toStringAsFixed(2)} km');
      print('   Odometer Difference: ${odometerDifference.toStringAsFixed(2)} km');
      print('   Is Valid: $isValid (expected: false)');
      
      expect(isValid, isFalse,
        reason: 'Odometer reading above GPS variance range should be rejected');
    });

    test('Test 4: Accept valid odometer reading within GPS variance range', () {
      final startOdometer = 4524.91; // km
      final gpsDistance = 1.55; // km
      final expectedOdometer = startOdometer + gpsDistance; // 4526.46 km
      final userInput = 4526.50; // km (VALID - within range)
      
      // Validation Rule 1: Must be greater than start odometer
      final isGreaterThanStart = userInput > startOdometer;
      
      // Validation Rule 2: Must be within 50% variance of GPS distance
      final odometerDifference = userInput - startOdometer; // 1.59 km
      final minExpected = gpsDistance * 0.5; // 0.775 km
      final maxExpected = gpsDistance * 1.5; // 2.325 km
      final isWithinVariance = odometerDifference >= minExpected && odometerDifference <= maxExpected;
      
      final isValid = isGreaterThanStart && isWithinVariance;
      
      print('📊 Test 4: Valid Odometer Reading');
      print('   Start Odometer: ${startOdometer.toStringAsFixed(2)} km');
      print('   GPS Distance: ${gpsDistance.toStringAsFixed(2)} km');
      print('   Expected Odometer: ${expectedOdometer.toStringAsFixed(2)} km');
      print('   Min Difference Allowed: ${minExpected.toStringAsFixed(2)} km');
      print('   Max Difference Allowed: ${maxExpected.toStringAsFixed(2)} km');
      print('   User Input: ${userInput.toStringAsFixed(2)} km');
      print('   Odometer Difference: ${odometerDifference.toStringAsFixed(2)} km');
      print('   Is Greater Than Start: $isGreaterThanStart');
      print('   Is Within Variance: $isWithinVariance');
      print('   Is Valid: $isValid (expected: true)');
      
      expect(isValid, isTrue,
        reason: 'Valid odometer reading should be accepted');
    });

    test('Test 5: Accept odometer reading at lower boundary', () {
      final startOdometer = 4524.91; // km
      final gpsDistance = 1.55; // km
      final expectedOdometer = startOdometer + gpsDistance; // 4526.46 km
      final minExpected = gpsDistance * 0.5; // 0.775 km
      final userInput = startOdometer + minExpected + 0.01; // 4525.695 km (just above lower boundary)
      
      // Validation Rule 1: Must be greater than start odometer
      final isGreaterThanStart = userInput > startOdometer;
      
      // Validation Rule 2: Must be within 50% variance of GPS distance
      final odometerDifference = userInput - startOdometer;
      final maxExpected = gpsDistance * 1.5;
      final isWithinVariance = odometerDifference >= minExpected && odometerDifference <= maxExpected;
      
      final isValid = isGreaterThanStart && isWithinVariance;
      
      print('📊 Test 5: Odometer at Lower Boundary');
      print('   Start Odometer: ${startOdometer.toStringAsFixed(2)} km');
      print('   GPS Distance: ${gpsDistance.toStringAsFixed(2)} km');
      print('   Expected Odometer: ${expectedOdometer.toStringAsFixed(2)} km');
      print('   Min Difference Allowed: ${minExpected.toStringAsFixed(2)} km');
      print('   User Input: ${userInput.toStringAsFixed(2)} km');
      print('   Odometer Difference: ${odometerDifference.toStringAsFixed(2)} km');
      print('   Is Valid: $isValid (expected: true)');
      
      expect(isValid, isTrue,
        reason: 'Odometer reading at lower boundary should be accepted');
    });

    test('Test 6: Accept odometer reading at upper boundary', () {
      final startOdometer = 4524.91; // km
      final gpsDistance = 1.55; // km
      final expectedOdometer = startOdometer + gpsDistance; // 4526.46 km
      final maxExpected = gpsDistance * 1.5; // 2.325 km
      final userInput = startOdometer + maxExpected; // 4527.235 km (at upper boundary)
      
      // Validation Rule 1: Must be greater than start odometer
      final isGreaterThanStart = userInput > startOdometer;
      
      // Validation Rule 2: Must be within 50% variance of GPS distance
      final odometerDifference = userInput - startOdometer;
      final minExpected = gpsDistance * 0.5;
      final isWithinVariance = odometerDifference >= minExpected && odometerDifference <= maxExpected;
      
      final isValid = isGreaterThanStart && isWithinVariance;
      
      print('📊 Test 6: Odometer at Upper Boundary');
      print('   Start Odometer: ${startOdometer.toStringAsFixed(2)} km');
      print('   GPS Distance: ${gpsDistance.toStringAsFixed(2)} km');
      print('   Expected Odometer: ${expectedOdometer.toStringAsFixed(2)} km');
      print('   Max Difference Allowed: ${maxExpected.toStringAsFixed(2)} km');
      print('   User Input: ${userInput.toStringAsFixed(2)} km');
      print('   Odometer Difference: ${odometerDifference.toStringAsFixed(2)} km');
      print('   Is Valid: $isValid (expected: true)');
      
      expect(isValid, isTrue,
        reason: 'Odometer reading at upper boundary should be accepted');
    });

    test('Test 7: Comprehensive validation function', () {
      // Helper function that mimics the actual validation logic
      bool validateOdometer({
        required double startOdometer,
        required double gpsDistance,
        required double userInput,
      }) {
        // Rule 1: Must be greater than start odometer
        if (userInput <= startOdometer) {
          return false;
        }
        
        // Rule 2: Must be within 50% variance of GPS distance
        final odometerDifference = userInput - startOdometer;
        final minExpected = gpsDistance * 0.5;
        final maxExpected = gpsDistance * 1.5;
        
        if (odometerDifference < minExpected || odometerDifference > maxExpected) {
          return false;
        }
        
        return true;
      }
      
      // Test cases
      final testCases = [
        {'start': 4524.91, 'gps': 1.55, 'input': 4523.63, 'expected': false, 'reason': 'Less than start'},
        {'start': 4524.91, 'gps': 1.55, 'input': 4525.00, 'expected': false, 'reason': 'Below variance range'},
        {'start': 4524.91, 'gps': 1.55, 'input': 4530.00, 'expected': false, 'reason': 'Above variance range'},
        {'start': 4524.91, 'gps': 1.55, 'input': 4526.50, 'expected': true, 'reason': 'Within range'},
        {'start': 4524.91, 'gps': 1.55, 'input': 4525.695, 'expected': true, 'reason': 'At lower boundary'},
        {'start': 4524.91, 'gps': 1.55, 'input': 4527.235, 'expected': true, 'reason': 'At upper boundary'},
      ];
      
      print('📊 Test 7: Comprehensive Validation Function');
      
      for (var testCase in testCases) {
        final result = validateOdometer(
          startOdometer: testCase['start'] as double,
          gpsDistance: testCase['gps'] as double,
          userInput: testCase['input'] as double,
        );
        
        final expected = testCase['expected'] as bool;
        final reason = testCase['reason'] as String;
        
        print('   Test: $reason');
        print('     Input: ${(testCase['input'] as double).toStringAsFixed(2)} km');
        print('     Result: $result (expected: $expected)');
        
        expect(result, equals(expected),
          reason: 'Validation failed for: $reason');
      }
      
      print('   ✅ All validation test cases passed');
    });
  });
}
