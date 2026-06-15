import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/retry_manager.dart';
import 'package:tada_tracking_system/services/backend/configuration_manager.dart';
import 'package:tada_tracking_system/services/backend/error_handler_service.dart';
import 'package:dio/dio.dart';

void main() {
  group('RetryManager', () {
    late RetryManager retryManager;
    late ConfigurationManager configManager;
    late ErrorHandlerService errorHandler;

    setUp(() {
      retryManager = RetryManager();
      configManager = ConfigurationManager();
      errorHandler = ErrorHandlerService();

      // Initialize services
      configManager.initialize();
      errorHandler.initialize();
      retryManager.initialize(
        configManager: configManager,
        errorHandler: errorHandler,
      );
    });

    group('calculateBackoffDelay', () {
      test('should calculate correct delay for attempt 0 (1 second)', () {
        final delay = retryManager.calculateBackoffDelay(0);
        expect(delay.inMilliseconds, equals(1000));
      });

      test('should calculate correct delay for attempt 1 (2 seconds)', () {
        final delay = retryManager.calculateBackoffDelay(1);
        expect(delay.inMilliseconds, equals(2000));
      });

      test('should calculate correct delay for attempt 2 (4 seconds)', () {
        final delay = retryManager.calculateBackoffDelay(2);
        expect(delay.inMilliseconds, equals(4000));
      });

      test('should calculate correct delay for attempt 3 (8 seconds)', () {
        final delay = retryManager.calculateBackoffDelay(3);
        expect(delay.inMilliseconds, equals(8000));
      });

      test('should calculate correct delay for attempt 4 (16 seconds)', () {
        final delay = retryManager.calculateBackoffDelay(4);
        expect(delay.inMilliseconds, equals(16000));
      });

      test('should calculate correct delay for attempt 5 (32 seconds)', () {
        final delay = retryManager.calculateBackoffDelay(5);
        expect(delay.inMilliseconds, equals(32000));
      });

      test('should cap delay at maximum (60 seconds) for attempt 6', () {
        final delay = retryManager.calculateBackoffDelay(6);
        // 1000 * 2^6 = 64000, but capped at 60000
        expect(delay.inMilliseconds, equals(60000));
      });

      test('should cap delay at maximum for attempt 10', () {
        final delay = retryManager.calculateBackoffDelay(10);
        expect(delay.inMilliseconds, equals(60000));
      });

      test('should handle negative attempt number by treating as 0', () {
        final delay = retryManager.calculateBackoffDelay(-1);
        expect(delay.inMilliseconds, equals(1000));
      });

      test('should follow exponential formula: delay = baseDelay * (multiplier ^ attemptNumber)', () {
        // Verify formula for multiple attempts
        expect(retryManager.calculateBackoffDelay(0).inMilliseconds, equals(1000)); // 1000 * 2^0
        expect(retryManager.calculateBackoffDelay(1).inMilliseconds, equals(2000)); // 1000 * 2^1
        expect(retryManager.calculateBackoffDelay(2).inMilliseconds, equals(4000)); // 1000 * 2^2
        expect(retryManager.calculateBackoffDelay(3).inMilliseconds, equals(8000)); // 1000 * 2^3
      });

      test('should never exceed maximum backoff delay', () {
        for (int i = 0; i <= 20; i++) {
          final delay = retryManager.calculateBackoffDelay(i);
          expect(delay.inMilliseconds, lessThanOrEqualTo(60000));
        }
      });

      test('should return Duration object', () {
        final delay = retryManager.calculateBackoffDelay(0);
        expect(delay, isA<Duration>());
      });
    });

    group('executeWithRetry', () {
      test('should execute operation successfully on first attempt', () async {
        int callCount = 0;
        final result = await retryManager.executeWithRetry<int>(() async {
          callCount++;
          return 42;
        });

        expect(result, equals(42));
        expect(callCount, equals(1));
      });

      test('should retry on failure and eventually succeed', () async {
        int callCount = 0;
        final result = await retryManager.executeWithRetry<int>(() async {
          callCount++;
          if (callCount < 3) {
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.connectionError,
            );
          }
          return 42;
        });

        expect(result, equals(42));
        expect(callCount, equals(3));
      });

      test('should throw after max retries exhausted', () async {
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

        // Should attempt maxRetries times (default 3)
        expect(callCount, equals(3));
      });

      test('should not retry on 4xx client errors', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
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

        // Should only attempt once (no retry for 4xx)
        expect(callCount, equals(1));
      });

      test('should retry on 5xx server errors', () async {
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

        // Should attempt maxRetries times (default 3)
        expect(callCount, equals(3));
      });

      test('should retry on timeout errors', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.receiveTimeout,
            );
          }),
          throwsA(isA<DioException>()),
        );

        // Should attempt maxRetries times (default 3)
        expect(callCount, equals(3));
      });

      test('should respect custom maxAttempts parameter', () async {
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
            maxAttempts: 5,
          ),
          throwsA(isA<DioException>()),
        );

        // Should attempt 5 times
        expect(callCount, equals(5));
      });

      test('should use default maxAttempts if invalid value provided', () async {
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
            maxAttempts: -1,
          ),
          throwsA(isA<DioException>()),
        );

        // Should use default (3)
        expect(callCount, equals(3));
      });

      test('should use custom shouldRetry function', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(
            () async {
              callCount++;
              throw Exception('Custom error');
            },
            shouldRetry: (error) => false, // Never retry
          ),
          throwsA(isA<Exception>()),
        );

        // Should only attempt once
        expect(callCount, equals(1));
      });

      test('should support generic return types', () async {
        final result = await retryManager.executeWithRetry<String>(() async {
          return 'success';
        });

        expect(result, equals('success'));
      });

      test('should support complex return types', () async {
        final result = await retryManager.executeWithRetry<Map<String, dynamic>>(
          () async {
            return {'key': 'value', 'number': 42};
          },
        );

        expect(result, equals({'key': 'value', 'number': 42}));
      });

      test('should handle async operations correctly', () async {
        int callCount = 0;
        final result = await retryManager.executeWithRetry<int>(() async {
          callCount++;
          await Future.delayed(Duration(milliseconds: 10));
          return callCount;
        });

        expect(result, equals(1));
      });

      test('should wait appropriate backoff delay between retries', () async {
        int callCount = 0;
        final stopwatch = Stopwatch()..start();

        expect(
          () => retryManager.executeWithRetry<int>(
            () async {
              callCount++;
              throw DioException(
                requestOptions: RequestOptions(path: '/test'),
                type: DioExceptionType.connectionError,
              );
            },
            maxAttempts: 3,
          ),
          throwsA(isA<DioException>()),
        );

        stopwatch.stop();

        // Should wait at least 1s (first retry) + 2s (second retry) = 3s
        // Allow some tolerance for execution time
        expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(2900));
      });

      test('should preserve exception information through retries', () async {
        final originalError = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
          error: 'Connection failed',
        );

        dynamic caughtError;
        try {
          await retryManager.executeWithRetry<int>(() async {
            throw originalError;
          });
        } catch (e) {
          caughtError = e;
        }

        expect(caughtError, isA<DioException>());
      });

      test('should handle null return values', () async {
        final result = await retryManager.executeWithRetry<String?>(() async {
          return null;
        });

        expect(result, isNull);
      });

      test('should handle zero maxAttempts by using default', () async {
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
            maxAttempts: 0,
          ),
          throwsA(isA<DioException>()),
        );

        // Should use default (3)
        expect(callCount, equals(3));
      });
    });

    group('getRetryConfiguration', () {
      test('should return retry configuration', () {
        final config = retryManager.getRetryConfiguration();

        expect(config, isA<Map<String, dynamic>>());
        expect(config.containsKey('maxRetries'), isTrue);
        expect(config.containsKey('baseDelayMs'), isTrue);
        expect(config.containsKey('backoffMultiplier'), isTrue);
        expect(config.containsKey('maxBackoffDelayMs'), isTrue);
      });

      test('should return correct configuration values', () {
        final config = retryManager.getRetryConfiguration();

        expect(config['maxRetries'], equals(3));
        expect(config['baseDelayMs'], equals(1000));
        expect(config['backoffMultiplier'], equals(2.0));
        expect(config['maxBackoffDelayMs'], equals(60000));
      });
    });

    group('calculateAllBackoffDelays', () {
      test('should calculate delays for all retry attempts', () {
        final delays = retryManager.calculateAllBackoffDelays();

        expect(delays.length, equals(3)); // Default maxRetries is 3
      });

      test('should return delays in correct order', () {
        final delays = retryManager.calculateAllBackoffDelays();

        expect(delays[0].inMilliseconds, equals(1000));
        expect(delays[1].inMilliseconds, equals(2000));
        expect(delays[2].inMilliseconds, equals(4000));
      });

      test('should return Duration objects', () {
        final delays = retryManager.calculateAllBackoffDelays();

        for (final delay in delays) {
          expect(delay, isA<Duration>());
        }
      });
    });

    group('Retry count validation', () {
      test('should validate retry count is never negative', () {
        for (int i = 0; i <= 10; i++) {
          final delay = retryManager.calculateBackoffDelay(i);
          expect(delay.inMilliseconds, greaterThan(0));
        }
      });

      test('should validate retry count never exceeds max retries', () async {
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

        expect(callCount, lessThanOrEqualTo(3));
      });
    });

    group('Backoff delay capping', () {
      test('should cap backoff delay at 60 seconds', () {
        for (int i = 0; i <= 20; i++) {
          final delay = retryManager.calculateBackoffDelay(i);
          expect(delay.inMilliseconds, lessThanOrEqualTo(60000));
        }
      });

      test('should cap delay exactly at 60 seconds for large attempt numbers', () {
        final delay = retryManager.calculateBackoffDelay(100);
        expect(delay.inMilliseconds, equals(60000));
      });
    });

    group('Error classification in retry logic', () {
      test('should not retry on validation errors (4xx)', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              response: Response(
                requestOptions: RequestOptions(path: '/test'),
                statusCode: 422,
              ),
              type: DioExceptionType.badResponse,
            );
          }),
          throwsA(isA<DioException>()),
        );

        expect(callCount, equals(1));
      });

      test('should retry on server errors (5xx)', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              response: Response(
                requestOptions: RequestOptions(path: '/test'),
                statusCode: 503,
              ),
              type: DioExceptionType.badResponse,
            );
          }),
          throwsA(isA<DioException>()),
        );

        expect(callCount, equals(3));
      });

      test('should retry on connection timeout', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.connectionTimeout,
            );
          }),
          throwsA(isA<DioException>()),
        );

        expect(callCount, equals(3));
      });

      test('should retry on receive timeout', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.receiveTimeout,
            );
          }),
          throwsA(isA<DioException>()),
        );

        expect(callCount, equals(3));
      });

      test('should retry on send timeout', () async {
        int callCount = 0;
        expect(
          () => retryManager.executeWithRetry<int>(() async {
            callCount++;
            throw DioException(
              requestOptions: RequestOptions(path: '/test'),
              type: DioExceptionType.sendTimeout,
            );
          }),
          throwsA(isA<DioException>()),
        );

        expect(callCount, equals(3));
      });

      test('should retry on network connection error', () async {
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
    });

    group('Exponential backoff formula validation', () {
      test('should follow formula: delay = baseDelay * (multiplier ^ attemptNumber)', () {
        // baseDelay = 1000ms, multiplier = 2.0
        expect(retryManager.calculateBackoffDelay(0).inMilliseconds, equals(1000)); // 1000 * 2^0 = 1000
        expect(retryManager.calculateBackoffDelay(1).inMilliseconds, equals(2000)); // 1000 * 2^1 = 2000
        expect(retryManager.calculateBackoffDelay(2).inMilliseconds, equals(4000)); // 1000 * 2^2 = 4000
        expect(retryManager.calculateBackoffDelay(3).inMilliseconds, equals(8000)); // 1000 * 2^3 = 8000
        expect(retryManager.calculateBackoffDelay(4).inMilliseconds, equals(16000)); // 1000 * 2^4 = 16000
        expect(retryManager.calculateBackoffDelay(5).inMilliseconds, equals(32000)); // 1000 * 2^5 = 32000
      });

      test('should increase exponentially until capped', () {
        final delays = <int>[];
        for (int i = 0; i <= 10; i++) {
          delays.add(retryManager.calculateBackoffDelay(i).inMilliseconds);
        }

        // Verify exponential growth until cap
        expect(delays[0], equals(1000));
        expect(delays[1], equals(2000));
        expect(delays[2], equals(4000));
        expect(delays[3], equals(8000));
        expect(delays[4], equals(16000));
        expect(delays[5], equals(32000));
        expect(delays[6], equals(60000)); // Capped
        expect(delays[7], equals(60000)); // Capped
        expect(delays[8], equals(60000)); // Capped
      });
    });
  });
}
