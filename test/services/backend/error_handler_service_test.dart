import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/error_handler_service.dart';

void main() {
  group('ErrorHandlerService', () {
    setUp(() {
      // Reset singleton for each test
      final service = ErrorHandlerService();
      service.initialize();
    });

    test('singleton instance returns same object', () {
      final instance1 = ErrorHandlerService();
      final instance2 = ErrorHandlerService();
      expect(identical(instance1, instance2), true);
    });

    test('initialize sets default locale', () {
      final service = ErrorHandlerService();
      service.initialize(locale: 'en');
      // Verify by checking that English messages are returned
      final message = service.getUserMessage(
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        ),
      );
      expect(message.contains('Network'), true);
    });

    test('setLocale changes error message language', () {
      final service = ErrorHandlerService();
      service.initialize(locale: 'en');

      final networkError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final englishMessage = service.getUserMessage(networkError);
      expect(englishMessage.contains('Network'), true);

      service.setLocale('es');
      final spanishMessage = service.getUserMessage(networkError);
      expect(spanishMessage.contains('conexión'), true);
    });

    group('Error Classification', () {
      test('classifyError identifies network errors', () {
        final service = ErrorHandlerService();
        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );

        expect(service.classifyError(error), ErrorType.networkError);
      });

      test('classifyError identifies timeout errors', () {
        final service = ErrorHandlerService();

        final connectionTimeout = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionTimeout,
        );
        expect(service.classifyError(connectionTimeout), ErrorType.timeoutError);

        final receiveTimeout = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.receiveTimeout,
        );
        expect(service.classifyError(receiveTimeout), ErrorType.timeoutError);

        final sendTimeout = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.sendTimeout,
        );
        expect(service.classifyError(sendTimeout), ErrorType.timeoutError);
      });

      test('classifyError identifies 4xx validation errors', () {
        final service = ErrorHandlerService();
        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 400,
          ),
        );

        expect(service.classifyError(error), ErrorType.validationError);
      });

      test('classifyError identifies 401 authentication errors', () {
        final service = ErrorHandlerService();
        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 401,
          ),
        );

        expect(service.classifyError(error), ErrorType.authenticationError);
      });

      test('classifyError identifies 403 authentication errors', () {
        final service = ErrorHandlerService();
        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 403,
          ),
        );

        expect(service.classifyError(error), ErrorType.authenticationError);
      });

      test('classifyError identifies 5xx server errors', () {
        final service = ErrorHandlerService();
        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 500,
          ),
        );

        expect(service.classifyError(error), ErrorType.serverError);
      });

      test('classifyError identifies AppException errors', () {
        final service = ErrorHandlerService();
        final error = AppException(
          message: 'Test error',
          type: ErrorType.validationError,
        );

        expect(service.classifyError(error), ErrorType.validationError);
      });

      test('classifyError defaults to unknown for unrecognized errors', () {
        final service = ErrorHandlerService();
        final error = Exception('Unknown error');

        expect(service.classifyError(error), ErrorType.unknownError);
      });
    });

    group('User-Friendly Messages', () {
      test('getUserMessage returns network error message in English', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );

        final message = service.getUserMessage(error);
        expect(message.contains('Network'), true);
        expect(message.contains('internet'), true);
      });

      test('getUserMessage returns network error message in Spanish', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'es');

        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );

        final message = service.getUserMessage(error);
        expect(message.contains('conexión'), true);
      });

      test('getUserMessage returns timeout error message in English', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.receiveTimeout,
        );

        final message = service.getUserMessage(error);
        expect(message.contains('timed out'), true);
      });

      test('getUserMessage returns validation error message in English', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 400,
            data: {'message': 'Invalid field'},
          ),
        );

        final message = service.getUserMessage(error);
        expect(message.contains('Invalid'), true);
      });

      test('getUserMessage returns server error message in English', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 500,
          ),
        );

        final message = service.getUserMessage(error);
        expect(message.contains('Server'), true);
        expect(message.contains('support'), true);
      });

      test('getUserMessage returns authentication error message in English', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 401,
          ),
        );

        final message = service.getUserMessage(error);
        expect(message.contains('Session'), true);
        expect(message.contains('log in'), true);
      });

      test('getUserMessage returns unknown error message in English', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final error = Exception('Unknown error');

        final message = service.getUserMessage(error);
        expect(message.contains('unexpected'), true);
      });

      test('getUserMessage never returns empty message', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final errors = [
          DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.connectionError,
          ),
          DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.receiveTimeout,
          ),
          DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/test'),
              statusCode: 500,
            ),
          ),
          Exception('Unknown'),
        ];

        for (final error in errors) {
          final message = service.getUserMessage(error);
          expect(message.isNotEmpty, true);
        }
      });
    });

    group('Retry Decision Logic', () {
      test('shouldRetry returns false for 4xx errors', () {
        final service = ErrorHandlerService();

        for (int statusCode = 400; statusCode < 500; statusCode++) {
          final error = DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/test'),
              statusCode: statusCode,
            ),
          );

          expect(service.shouldRetry(error), false,
              reason: 'Should not retry for status code $statusCode');
        }
      });

      test('shouldRetry returns true for 5xx errors', () {
        final service = ErrorHandlerService();

        for (int statusCode = 500; statusCode < 600; statusCode++) {
          final error = DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/test'),
              statusCode: statusCode,
            ),
          );

          expect(service.shouldRetry(error), true,
              reason: 'Should retry for status code $statusCode');
        }
      });

      test('shouldRetry returns true for timeout errors', () {
        final service = ErrorHandlerService();

        final timeoutErrors = [
          DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.connectionTimeout,
          ),
          DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.receiveTimeout,
          ),
          DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.sendTimeout,
          ),
        ];

        for (final error in timeoutErrors) {
          expect(service.shouldRetry(error), true);
        }
      });

      test('shouldRetry returns true for network errors', () {
        final service = ErrorHandlerService();

        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );

        expect(service.shouldRetry(error), true);
      });

      test('shouldRetry returns true for AppException with retryable types', () {
        final service = ErrorHandlerService();

        final retryableErrors = [
          AppException(
            message: 'Server error',
            type: ErrorType.serverError,
          ),
          AppException(
            message: 'Timeout error',
            type: ErrorType.timeoutError,
          ),
          AppException(
            message: 'Network error',
            type: ErrorType.networkError,
          ),
        ];

        for (final error in retryableErrors) {
          expect(service.shouldRetry(error), true);
        }
      });

      test('shouldRetry returns false for AppException with non-retryable types', () {
        final service = ErrorHandlerService();

        final nonRetryableErrors = [
          AppException(
            message: 'Validation error',
            type: ErrorType.validationError,
          ),
          AppException(
            message: 'Auth error',
            type: ErrorType.authenticationError,
          ),
          AppException(
            message: 'Unknown error',
            type: ErrorType.unknownError,
          ),
        ];

        for (final error in nonRetryableErrors) {
          expect(service.shouldRetry(error), false);
        }
      });
    });

    group('Error Logging', () {
      test('logError logs error with context', () {
        final service = ErrorHandlerService();

        final error = DioException(
          requestOptions: RequestOptions(path: '/api/test'),
          type: DioExceptionType.connectionError,
        );

        // Should not throw
        service.logError(
          error,
          context: 'Testing error logging',
          endpoint: '/api/test',
          retryCount: 1,
        );
      });

      test('logError logs error without context', () {
        final service = ErrorHandlerService();

        final error = DioException(
          requestOptions: RequestOptions(path: '/api/test'),
          type: DioExceptionType.receiveTimeout,
        );

        // Should not throw
        service.logError(error);
      });

      test('logError logs error with retry count', () {
        final service = ErrorHandlerService();

        final error = DioException(
          requestOptions: RequestOptions(path: '/api/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/test'),
            statusCode: 500,
          ),
        );

        // Should not throw
        service.logError(error, retryCount: 2);
      });
    });

    group('Exception Conversion', () {
      test('toAppException converts DioException to AppException', () {
        final service = ErrorHandlerService();

        final dioError = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );

        final appError = service.toAppException(dioError);

        expect(appError is AppException, true);
        expect(appError.type, ErrorType.networkError);
        expect(appError.originalError, dioError);
      });

      test('toAppException preserves error message', () {
        final service = ErrorHandlerService();
        service.initialize(locale: 'en');

        final dioError = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.receiveTimeout,
        );

        final appError = service.toAppException(dioError);

        expect(appError.message.contains('timed out'), true);
      });
    });

    group('Error Details', () {
      test('getErrorDetails returns complete error information', () {
        final service = ErrorHandlerService();

        final error = DioException(
          requestOptions: RequestOptions(path: '/api/test', method: 'POST'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/test'),
            statusCode: 500,
            data: {'error': 'Server error'},
          ),
        );

        final details = service.getErrorDetails(error);

        expect(details.containsKey('errorType'), true);
        expect(details.containsKey('userMessage'), true);
        expect(details.containsKey('shouldRetry'), true);
        expect(details.containsKey('timestamp'), true);
        expect(details.containsKey('statusCode'), true);
        expect(details['statusCode'], 500);
      });

      test('getErrorDetails includes request details', () {
        final service = ErrorHandlerService();

        final error = DioException(
          requestOptions: RequestOptions(path: '/api/test', method: 'GET'),
          type: DioExceptionType.connectionError,
        );

        final details = service.getErrorDetails(error);

        expect(details.containsKey('requestPath'), true);
        expect(details.containsKey('requestMethod'), true);
        expect(details['requestPath'], '/api/test');
        expect(details['requestMethod'], 'GET');
      });
    });

    group('AppException', () {
      test('AppException stores all fields', () {
        final originalError = Exception('Original');
        final stackTrace = StackTrace.current;

        final appError = AppException(
          message: 'Test error',
          type: ErrorType.validationError,
          originalError: originalError,
          stackTrace: stackTrace,
        );

        expect(appError.message, 'Test error');
        expect(appError.type, ErrorType.validationError);
        expect(appError.originalError, originalError);
        expect(appError.stackTrace, stackTrace);
      });

      test('AppException toString returns formatted string', () {
        final appError = AppException(
          message: 'Test error',
          type: ErrorType.networkError,
        );

        final str = appError.toString();
        expect(str.contains('AppException'), true);
        expect(str.contains('networkError'), true);
        expect(str.contains('Test error'), true);
      });
    });
  });

  group('ErrorHandlerService - Property-Based Tests', () {
    setUp(() {
      final service = ErrorHandlerService();
      service.initialize();
    });

    test('error classification is deterministic', () {
      final service = ErrorHandlerService();

      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final type1 = service.classifyError(error);
      final type2 = service.classifyError(error);

      expect(type1, type2);
    });

    test('user message is never empty for any error type', () {
      final service = ErrorHandlerService();
      service.initialize(locale: 'en');

      final errorTypes = [
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        ),
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.receiveTimeout,
        ),
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 400,
          ),
        ),
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 500,
          ),
        ),
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 401,
          ),
        ),
      ];

      for (final error in errorTypes) {
        final message = service.getUserMessage(error);
        expect(message.isNotEmpty, true);
      }
    });

    test('retry decision is consistent for same error', () {
      final service = ErrorHandlerService();

      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 500,
        ),
      );

      final shouldRetry1 = service.shouldRetry(error);
      final shouldRetry2 = service.shouldRetry(error);

      expect(shouldRetry1, shouldRetry2);
    });

    test('4xx errors never trigger retry', () {
      final service = ErrorHandlerService();

      for (int statusCode = 400; statusCode < 500; statusCode++) {
        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: statusCode,
          ),
        );

        expect(service.shouldRetry(error), false);
      }
    });

    test('5xx errors always trigger retry', () {
      final service = ErrorHandlerService();

      for (int statusCode = 500; statusCode < 600; statusCode++) {
        final error = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: statusCode,
          ),
        );

        expect(service.shouldRetry(error), true);
      }
    });

    test('error details always contain required fields', () {
      final service = ErrorHandlerService();

      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final details = service.getErrorDetails(error);

      expect(details.containsKey('errorType'), true);
      expect(details.containsKey('userMessage'), true);
      expect(details.containsKey('shouldRetry'), true);
      expect(details.containsKey('timestamp'), true);
    });

    test('locale change affects all subsequent messages', () {
      final service = ErrorHandlerService();

      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      service.setLocale('en');
      final englishMessage = service.getUserMessage(error);

      service.setLocale('es');
      final spanishMessage = service.getUserMessage(error);

      expect(englishMessage != spanishMessage, true);
    });

    test('metamorphic: same error type produces same classification', () {
      final service = ErrorHandlerService();

      final error1 = DioException(
        requestOptions: RequestOptions(path: '/test1'),
        type: DioExceptionType.connectionError,
      );

      final error2 = DioException(
        requestOptions: RequestOptions(path: '/test2'),
        type: DioExceptionType.connectionError,
      );

      expect(service.classifyError(error1), service.classifyError(error2));
    });

    test('round-trip: convert to AppException and back preserves type', () {
      final service = ErrorHandlerService();

      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.receiveTimeout,
      );

      final appError = service.toAppException(dioError);
      final classifiedType = service.classifyError(appError);

      expect(classifiedType, ErrorType.timeoutError);
    });

    test('idempotence: logging same error multiple times succeeds', () {
      final service = ErrorHandlerService();

      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      // Should not throw
      service.logError(error);
      service.logError(error);
      service.logError(error);
    });

    test('error details are consistent across multiple calls', () {
      final service = ErrorHandlerService();

      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 500,
        ),
      );

      final details1 = service.getErrorDetails(error);
      final details2 = service.getErrorDetails(error);

      expect(details1['errorType'], details2['errorType']);
      expect(details1['shouldRetry'], details2['shouldRetry']);
    });
  });
}
