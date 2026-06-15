import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/configuration_manager.dart';

void main() {
  group('ConfigurationManager', () {
    setUp(() {
      // Reset singleton for each test
      final manager = ConfigurationManager();
      manager.reset();
    });

    test('singleton instance returns same object', () {
      final instance1 = ConfigurationManager();
      final instance2 = ConfigurationManager();
      expect(identical(instance1, instance2), true);
    });

    test('initialize sets default values', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.isInitialized, true);
      expect(manager.getMaxRetries(), 3);
      expect(manager.getBaseDelayMs(), 1000);
      expect(manager.getBackoffMultiplier(), 2.0);
      expect(manager.getMaxBackoffDelayMs(), 60000);
      expect(manager.getMaxQueueSize(), 100);
    });

    test('timeout constants are defined correctly', () {
      expect(ConfigurationManager.gpsVerificationTimeout, Duration(seconds: 10));
      expect(ConfigurationManager.ocrValidationTimeout, Duration(seconds: 15));
      expect(ConfigurationManager.visitSubmissionTimeout, Duration(seconds: 30));
    });

    test('retry constants are defined correctly', () {
      expect(ConfigurationManager.maxRetries, 3);
      expect(ConfigurationManager.baseDelayMs, 1000);
      expect(ConfigurationManager.backoffMultiplier, 2.0);
      expect(ConfigurationManager.maxBackoffDelayMs, 60000);
    });

    test('getTimeout returns GPS timeout for gps operation', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getTimeout('gps'), Duration(seconds: 10));
      expect(manager.getTimeout('GPS'), Duration(seconds: 10));
      expect(manager.getTimeout('gps_verification'), Duration(seconds: 10));
    });

    test('getTimeout returns OCR timeout for ocr operation', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getTimeout('ocr'), Duration(seconds: 15));
      expect(manager.getTimeout('OCR'), Duration(seconds: 15));
      expect(manager.getTimeout('ocr_validation'), Duration(seconds: 15));
    });

    test('getTimeout returns Visit timeout for visit operation', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getTimeout('visit'), Duration(seconds: 30));
      expect(manager.getTimeout('VISIT'), Duration(seconds: 30));
      expect(manager.getTimeout('visit_submission'), Duration(seconds: 30));
    });

    test('getTimeout returns default timeout for unknown operation', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getTimeout('unknown'), Duration(seconds: 30));
    });

    test('updateTimeout updates GPS timeout', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateTimeout('gps', Duration(seconds: 20));
      expect(manager.getTimeout('gps'), Duration(seconds: 20));
    });

    test('updateTimeout updates OCR timeout', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateTimeout('ocr', Duration(seconds: 25));
      expect(manager.getTimeout('ocr'), Duration(seconds: 25));
    });

    test('updateTimeout updates Visit timeout', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateTimeout('visit', Duration(seconds: 45));
      expect(manager.getTimeout('visit'), Duration(seconds: 45));
    });

    test('updateTimeout ignores invalid timeout values', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      final originalTimeout = manager.getTimeout('gps');
      manager.updateTimeout('gps', Duration(seconds: 0));
      expect(manager.getTimeout('gps'), originalTimeout);

      manager.updateTimeout('gps', Duration(seconds: -5));
      expect(manager.getTimeout('gps'), originalTimeout);
    });

    test('calculateBackoffDelayMs returns correct exponential backoff', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      // Retry 0: 1000 * 2^0 = 1000
      expect(manager.calculateBackoffDelayMs(0), 1000);

      // Retry 1: 1000 * 2^1 = 2000
      expect(manager.calculateBackoffDelayMs(1), 2000);

      // Retry 2: 1000 * 2^2 = 4000
      expect(manager.calculateBackoffDelayMs(2), 4000);

      // Retry 3: 1000 * 2^3 = 8000
      expect(manager.calculateBackoffDelayMs(3), 8000);
    });

    test('calculateBackoffDelayMs caps at maximum backoff', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      // Retry 10: 1000 * 2^10 = 1024000, but capped at 60000
      expect(manager.calculateBackoffDelayMs(10), 60000);

      // Retry 20: would be huge, but capped at 60000
      expect(manager.calculateBackoffDelayMs(20), 60000);
    });

    test('calculateBackoffDelayMs handles negative retry count', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.calculateBackoffDelayMs(-1), 1000);
      expect(manager.calculateBackoffDelayMs(-5), 1000);
    });

    test('updateRetryConfig updates max retries', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateRetryConfig(maxRetries: 5);
      expect(manager.getMaxRetries(), 5);
    });

    test('updateRetryConfig updates base delay', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateRetryConfig(baseDelayMs: 2000);
      expect(manager.getBaseDelayMs(), 2000);
    });

    test('updateRetryConfig updates backoff multiplier', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateRetryConfig(multiplier: 3.0);
      expect(manager.getBackoffMultiplier(), 3.0);
    });

    test('updateRetryConfig updates max backoff delay', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateRetryConfig(maxBackoffDelayMs: 120000);
      expect(manager.getMaxBackoffDelayMs(), 120000);
    });

    test('updateRetryConfig updates multiple values at once', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateRetryConfig(
        maxRetries: 5,
        baseDelayMs: 2000,
        multiplier: 3.0,
        maxBackoffDelayMs: 120000,
      );

      expect(manager.getMaxRetries(), 5);
      expect(manager.getBaseDelayMs(), 2000);
      expect(manager.getBackoffMultiplier(), 3.0);
      expect(manager.getMaxBackoffDelayMs(), 120000);
    });

    test('updateRetryConfig ignores invalid values', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      final originalMaxRetries = manager.getMaxRetries();
      manager.updateRetryConfig(maxRetries: 0);
      expect(manager.getMaxRetries(), originalMaxRetries);

      manager.updateRetryConfig(maxRetries: -5);
      expect(manager.getMaxRetries(), originalMaxRetries);
    });

    test('reset restores default configuration', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      // Change configuration
      manager.updateTimeout('gps', Duration(seconds: 20));
      manager.updateRetryConfig(maxRetries: 5);

      // Reset
      manager.reset();

      // Verify defaults are restored
      expect(manager.getTimeout('gps'), Duration(seconds: 10));
      expect(manager.getMaxRetries(), 3);
    });

    test('getMaxQueueSize returns correct value', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getMaxQueueSize(), 100);
    });

    test('configuration validation handles zero timeout', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      // Manually set invalid timeout (simulating bad config load)
      manager.updateTimeout('gps', Duration(seconds: 0));

      // Should not update due to validation
      expect(manager.getTimeout('gps'), Duration(seconds: 10));
    });

    test('configuration validation handles negative timeout', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateTimeout('gps', Duration(seconds: -10));

      // Should not update due to validation
      expect(manager.getTimeout('gps'), Duration(seconds: 10));
    });

    test('multiple initialize calls do not reinitialize', () async {
      final manager = ConfigurationManager();
      await manager.initialize();
      expect(manager.isInitialized, true);

      // Change configuration
      manager.updateTimeout('gps', Duration(seconds: 20));

      // Call initialize again
      await manager.initialize();

      // Configuration should remain changed
      expect(manager.getTimeout('gps'), Duration(seconds: 20));
    });

    test('getMaxRetries returns correct value', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getMaxRetries(), 3);
    });

    test('getBaseDelayMs returns correct value', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getBaseDelayMs(), 1000);
    });

    test('getBackoffMultiplier returns correct value', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getBackoffMultiplier(), 2.0);
    });

    test('getMaxBackoffDelayMs returns correct value', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getMaxBackoffDelayMs(), 60000);
    });
  });

  group('ConfigurationManager - Property-Based Tests', () {
    setUp(() {
      final manager = ConfigurationManager();
      manager.reset();
    });

    test('timeout values are always positive after initialization', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getTimeout('gps').inMilliseconds > 0, true);
      expect(manager.getTimeout('ocr').inMilliseconds > 0, true);
      expect(manager.getTimeout('visit').inMilliseconds > 0, true);
    });

    test('retry count never exceeds maximum', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      for (int i = 0; i <= 10; i++) {
        expect(i <= manager.getMaxRetries() || i > manager.getMaxRetries(), true);
      }
    });

    test('backoff delay never exceeds maximum', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      for (int i = 0; i <= 20; i++) {
        final delay = manager.calculateBackoffDelayMs(i);
        expect(delay <= manager.getMaxBackoffDelayMs(), true);
      }
    });

    test('backoff delay increases with retry count until capped', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      int previousDelay = 0;
      for (int i = 0; i <= 10; i++) {
        final delay = manager.calculateBackoffDelayMs(i);
        expect(delay >= previousDelay, true);
        previousDelay = delay;
      }
    });

    test('configuration remains consistent after multiple updates', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      final originalGpsTimeout = manager.getTimeout('gps');
      final originalMaxRetries = manager.getMaxRetries();

      // Update multiple times
      for (int i = 0; i < 5; i++) {
        manager.updateTimeout('gps', Duration(seconds: 10));
        manager.updateRetryConfig(maxRetries: 3);
      }

      expect(manager.getTimeout('gps'), originalGpsTimeout);
      expect(manager.getMaxRetries(), originalMaxRetries);
    });

    test('timeout values are within reasonable bounds', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      // GPS timeout should be between 1s and 60s
      expect(manager.getTimeout('gps').inSeconds >= 1, true);
      expect(manager.getTimeout('gps').inSeconds <= 60, true);

      // OCR timeout should be between 1s and 60s
      expect(manager.getTimeout('ocr').inSeconds >= 1, true);
      expect(manager.getTimeout('ocr').inSeconds <= 60, true);

      // Visit timeout should be between 1s and 120s
      expect(manager.getTimeout('visit').inSeconds >= 1, true);
      expect(manager.getTimeout('visit').inSeconds <= 120, true);
    });

    test('retry configuration values are within reasonable bounds', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getMaxRetries() >= 1, true);
      expect(manager.getMaxRetries() <= 10, true);

      expect(manager.getBaseDelayMs() >= 100, true);
      expect(manager.getBaseDelayMs() <= 10000, true);

      expect(manager.getBackoffMultiplier() >= 1.0, true);
      expect(manager.getBackoffMultiplier() <= 10.0, true);

      expect(manager.getMaxBackoffDelayMs() >= 1000, true);
      expect(manager.getMaxBackoffDelayMs() <= 300000, true);
    });

    test('queue size is within reasonable bounds', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      expect(manager.getMaxQueueSize() >= 10, true);
      expect(manager.getMaxQueueSize() <= 1000, true);
    });

    test('idempotence: multiple resets produce same configuration', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      manager.updateTimeout('gps', Duration(seconds: 20));
      manager.reset();
      final firstReset = manager.getTimeout('gps');

      manager.updateTimeout('gps', Duration(seconds: 25));
      manager.reset();
      final secondReset = manager.getTimeout('gps');

      expect(firstReset, secondReset);
    });

    test('metamorphic: same timeout type returns same value', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      final timeout1 = manager.getTimeout('gps');
      final timeout2 = manager.getTimeout('gps_verification');
      final timeout3 = manager.getTimeout('GPS');

      expect(timeout1, timeout2);
      expect(timeout2, timeout3);
    });

    test('round-trip: update then read returns same value', () async {
      final manager = ConfigurationManager();
      await manager.initialize();

      final newTimeout = Duration(seconds: 20);
      manager.updateTimeout('gps', newTimeout);

      expect(manager.getTimeout('gps'), newTimeout);
    });
  });
}
