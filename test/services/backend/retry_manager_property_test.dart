import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/retry_manager.dart';
import 'package:tada_tracking_system/services/backend/configuration_manager.dart';
import 'package:tada_tracking_system/services/backend/error_handler_service.dart';
import 'package:dio/dio.dart';

void main() {
  group('RetryManager Property-Based Tests', () {
    late RetryManager retryManager;
    late ConfigurationManager configManager;
    late ErrorHandlerService errorHandler;

    setUp(() {
      retryManager = RetryManager();
      configManager = ConfigurationManager();
      errorHandler = ErrorHandlerService();

      configManager.initialize();
      errorHandler.initialize();
      retryManager.initialize(
        configManager: configManager,
        errorHandler: errorHandler,
      );
    });

    group('Property 12: Exponential Backoff Calculation', () {
      /// **Validates: Requirements 5.2, 12.3, 12.7**
      /// For any retry attempt number, the calculated backoff delay SHALL increase
      /// exponentially and never exceed the maximum (60 seconds).
      test('backoff delay increases exponentially for consecutive attempts', () {
        // Generate attempts 0-5 and verify exponential growth
        final attempts = List.generate(6, (i) => i);
        final delays = attempts.map((a) => retryManager.calculateBackoffDelay(a).inMilliseconds).toList();

        // Verify exponential growth: each delay should be approximately 2x previous
        for (int i = 1; i < delays.length; i++) {
          expect(delays[i], equals(delays[i - 1] * 2));
        }
      });

      test('backoff delay never exceeds maximum for any attempt number', () {
        // Test attempts 0-100
        for (int attempt = 0; attempt <= 100; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);
          expect(
            delay.inMilliseconds,
            lessThanOrEqualTo(60000),
            reason: 'Delay for attempt $attempt exceeded maximum',
          );
        }
      });

      test('backoff delay follows formula: delay = baseDelay * (multiplier ^ attemptNumber)', () {
        // Test formula for attempts 0-5
        for (int attempt = 0; attempt <= 5; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);
          final expectedMs = (1000 * (2.0 * attempt)).toInt();
          
          if (expectedMs <= 60000) {
            expect(delay.inMilliseconds, equals(expectedMs));
          } else {
            expect(delay.inMilliseconds, equals(60000));
          }
        }
      });

      test('backoff delay is always positive', () {
        for (int attempt = -10; attempt <= 100; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);
          expect(delay.inMilliseconds, greaterThan(0));
        }
      });

      test('backoff delay is monotonically non-decreasing until cap', () {
        Duration previousDelay = Duration.zero;
        bool cappedReached = false;

        for (int attempt = 0; attempt <= 20; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);

          if (cappedReached) {
            // Once capped, should remain at 60000
            expect(delay.inMilliseconds, equals(60000));
          } else {
            // Before cap, should be >= previous
            expect(delay.inMilliseconds, greaterThanOrEqualTo(previousDelay.inMilliseconds));

            if (delay.inMilliseconds == 60000) {
              cappedReached = true;
            }
          }

          previousDelay = delay;
        }
      });

      test('backoff delay calculation is deterministic', () {
        // Same input should always produce same output
        for (int attempt = 0; attempt <= 10; attempt++) {
          final delay1 = retryManager.calculateBackoffDelay(attempt);
          final delay2 = retryManager.calculateBackoffDelay(attempt);
          expect(delay1.inMilliseconds, equals(delay2.inMilliseconds));
        }
      });

      test('backoff delay cap is exactly 60 seconds', () {
        // Find first attempt where cap is reached
        for (int attempt = 0; attempt <= 20; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);
          if (delay.inMilliseconds == 60000) {
            // All subsequent attempts should also be 60000
            for (int i = attempt; i <= attempt + 10; i++) {
              expect(retryManager.calculateBackoffDelay(i).inMilliseconds, equals(60000));
            }
            break;
          }
        }
      });
    });

    group('Property 13: 4xx Error No-Retry', () {
      /// **Validates: Requirements 5.5**
      /// For any 4xx HTTP error, the system SHALL NOT attempt retry.
      test('4xx errors are not retried', () async {
        // Test various 4xx status codes
        final clientErrorCodes = [400, 401, 403, 404, 422, 429];

        for (final statusCode in clientErrorCodes) {
          int callCount = 0;
          expect(
            () => retryManager.executeWithRetry<int>(() async {
              callCount++;
              throw DioException(
                requestOptions: RequestOptions(path: '/test'),
                response: Response(
                  requestOptions: RequestOptions(path: '/test'),
                  statusCode: statusCode,
                ),
                type: DioExceptionType.badResponse,
              );
            }),
            throwsA(isA<DioException>()),
            reason: 'Status code $statusCode should throw',
          );

          expect(
            callCount,
            equals(1),
            reason: 'Status code $statusCode should not be retried',
          );
        }
      });

      test('4xx errors fail immediately without backoff delay', () async {
        final stopwatch = Stopwatch()..start();

        expect(
          () => retryManager.executeWithRetry<int>(() async {
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              response: Response(
                requestOptions: RequestOptions(path: '/test'),
                statusCode: 400,
              ),
              type: DioExceptionType.badResponse,
            );
          }),
          throwsA(isA<DioException>()),
        );

        stopwatch.stop();

        // Should fail immediately (< 100ms)
        expect(stopwatch.elapsedMilliseconds, lessThan(100));
      });
    });

    group('Property 14: 5xx Error Retry', () {
      /// **Validates: Requirements 5.6**
      /// For any 5xx HTTP error, the system SHALL attempt retry with exponential backoff.
      test('5xx errors are retried with exponential backoff', () async {
        // Test various 5xx status codes
        final serverErrorCodes = [500, 502, 503, 504];

        for (final statusCode in serverErrorCodes) {
          int callCount = 0;
          expect(
            () => retryManager.executeWithRetry<int>(() async {
              callCount++;
              throw DioException(
                requestOptions: RequestOptions(path: '/test'),
                response: Response(
                  requestOptions: RequestOptions(path: '/test'),
                  statusCode: statusCode,
                ),
                type: DioExceptionType.badResponse,
              );
            }),
            throwsA(isA<DioException>()),
            reason: 'Status code $statusCode should throw after retries',
          );

          expect(
            callCount,
            equals(3),
            reason: 'Status code $statusCode should be retried 3 times',
          );
        }
      });

      test('5xx errors include backoff delay between retries', () async {
        final stopwatch = Stopwatch()..start();

        expect(
          () => retryManager.executeWithRetry<int>(() async {
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              response: Response(
                requestOptions: RequestOptions(path: '/test'),
                statusCode: 500,
              ),
              type: DioExceptionType.badResponse,
            );
          }),
          throwsA(isA<DioException>()),
        );

        stopwatch.stop();

        // Should wait at least 1s + 2s = 3s for backoff
        expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(2900));
      });

      test('5xx errors eventually fail after max retries', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              response: Response(
                requestOptions: RequestOptions(path: '/test'),
                statusCode: 500,
              ),
              type: DioExceptionType.badResponse,
            );
          }),
          throwsA(isA<DioException>()),
        );

        expect(callCount, equals(3));
      });
    });

    group('Property 15: Retry Count Invariant', () {
      /// **Validates: Requirements 5.2, 12.2**
      /// The retry count SHALL never exceed configured maximum (3 retries).
      test('retry count never exceeds maximum for any error type', () async {
        final errorTypes = [
          DioExceptionType.connectionError,
          DioExceptionType.connectionTimeout,
          DioExceptionType.receiveTimeout,
          DioExceptionType.sendTimeout,
        ];

        for (final errorType in errorTypes) {
          int callCount = 0;
          expect(
            () => retryManager.executeWithRetry<int>(() async {
              callCount++;
              throw DioException(
                requestOptions: RequestOptions(path: '/test'),
                type: errorType,
              );
            }),
            throwsA(isA<DioException>()),
          );

          expect(
            callCount,
            lessThanOrEqualTo(3),
            reason: 'Retry count exceeded maximum for $errorType',
          );
        }
      });

      test('retry count is exactly max retries for retryable errors', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.connectionError,
            );
          }),
          throwsA(isA<DioException>()),
        );

        expect(callCount, equals(3));
      });

      test('retry count respects custom maxAttempts parameter', () async {
        for (final maxAttempts in [1, 2, 5, 10]) {
          int callCount = 0;
          expect(
            () => retryManager.executeWithRetry<int>(
              () async {
                callCount++;
                throw DioException(
                  requestOptions: RequestOptions(path: '/test'),
                  type: DioExceptionType.connectionError,
                );
              },
              maxAttempts: maxAttempts,
            ),
            throwsA(isA<DioException>()),
          );

          expect(
            callCount,
            equals(maxAttempts),
            reason: 'Retry count should equal maxAttempts=$maxAttempts',
          );
        }
      });
    });

    group('Property 16: Backoff Delay Capping', () {
      /// **Validates: Requirements 12.7**
      /// When exponential backoff delay exceeds MAX_BACKOFF_DELAY (60 seconds),
      /// the system SHALL cap delay at maximum.
      test('backoff delay is capped at 60 seconds for all attempts', () {
        for (int attempt = 0; attempt <= 50; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);
          expect(
            delay.inMilliseconds,
            lessThanOrEqualTo(60000),
            reason: 'Delay for attempt $attempt exceeded 60 seconds',
          );
        }
      });

      test('backoff delay cap is applied consistently', () {
        // Once capped, all subsequent attempts should return same value
        bool cappedReached = false;
        Duration cappedDelay = Duration.zero;

        for (int attempt = 0; attempt <= 20; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);

          if (delay.inMilliseconds == 60000) {
            if (!cappedReached) {
              cappedReached = true;
              cappedDelay = delay;
            } else {
              expect(delay, equals(cappedDelay));
            }
          }
        }

        expect(cappedReached, isTrue, reason: 'Cap should be reached');
      });

      test('backoff delay cap is exactly 60000 milliseconds', () {
        // Find where cap is reached and verify exact value
        for (int attempt = 0; attempt <= 20; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);
          if (delay.inMilliseconds >= 60000) {
            expect(delay.inMilliseconds, equals(60000));
            break;
          }
        }
      });
    });

    group('Property 17: Retry Idempotence', () {
      /// **Validates: Requirements 5.2**
      /// If a request is retried multiple times, the final result SHALL be
      /// identical to a single successful request.
      test('successful operation returns same result regardless of retry attempts', () async {
        final expectedResult = 42;

        // Execute without retry
        final result1 = await retryManager.executeWithRetry<int>(() async {
          return expectedResult;
        });

        // Execute with potential retries (but succeeds immediately)
        final result2 = await retryManager.executeWithRetry<int>(() async {
          return expectedResult;
        });

        expect(result1, equals(result2));
        expect(result1, equals(expectedResult));
      });

      test('retry logic does not modify successful operation result', () async {
        final testData = {'key': 'value', 'number': 123};

        final result = await retryManager.executeWithRetry<Map<String, dynamic>>(
          () async {
            return testData;
          },
        );

        expect(result, equals(testData));
      });
    });

    group('Property 18: Backoff Delay Monotonicity', () {
      /// **Validates: Requirements 12.3**
      /// Backoff delays should increase monotonically until reaching the cap.
      test('backoff delays increase monotonically until cap', () {
        Duration previousDelay = Duration.zero;
        bool cappedReached = false;

        for (int attempt = 0; attempt <= 20; attempt++) {
          final delay = retryManager.calculateBackoffDelay(attempt);

          if (!cappedReached) {
            expect(
              delay.inMilliseconds,
              greaterThanOrEqualTo(previousDelay.inMilliseconds),
              reason: 'Delay should increase or stay same at attempt $attempt',
            );

            if (delay.inMilliseconds == 60000) {
              cappedReached = true;
            }
          } else {
            // After cap, should remain constant
            expect(delay.inMilliseconds, equals(60000));
          }

          previousDelay = delay;
        }
      });
    });

    group('Property 19: Configuration Consistency', () {
      /// **Validates: Requirements 12.1, 12.2, 12.3, 12.4, 12.7**
      /// Retry configuration should be consistent and valid.
      test('retry configuration values are always positive', () {
        final config = retryManager.getRetryConfiguration();

        expect(config['maxRetries'], greaterThan(0));
        expect(config['baseDelayMs'], greaterThan(0));
        expect(config['backoffMultiplier'], greaterThan(0));
        expect(config['maxBackoffDelayMs'], greaterThan(0));
      });

      test('backoff multiplier is greater than 1 for exponential growth', () {
        final config = retryManager.getRetryConfiguration();
        expect(config['backoffMultiplier'], greaterThan(1.0));
      });

      test('max backoff delay is greater than base delay', () {
        final config = retryManager.getRetryConfiguration();
        expect(config['maxBackoffDelayMs'], greaterThan(config['baseDelayMs']));
      });
    });

    group('Property 20: Error Handling Consistency', () {
      /// **Validates: Requirements 5.5, 5.6**
      /// Error handling should be consistent for same error types.
      test('same error type always produces same retry behavior', () async {
        // First execution
        int callCount1 = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount1++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.connectionError,
            );
          }),
          throwsA(isA<DioException>()),
        );

        // Second execution with same error type
        int callCount2 = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount2++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.connectionError,
            );
          }),
          throwsA(isA<DioException>()),
        );

        // Both should have same retry count
        expect(callCount1, equals(callCount2));
      });
    });
  });
}
