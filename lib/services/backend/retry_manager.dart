import 'package:flutter/foundation.dart';
import 'configuration_manager.dart';
import 'error_handler_service.dart';

/// Service for managing retry logic with exponential backoff
/// Implements exponential backoff formula: delay = min(baseDelay * (multiplier ^ retryCount), maxBackoff)
class RetryManager {
  static final RetryManager _instance = RetryManager._();

  factory RetryManager() => _instance;

  RetryManager._();

  late ConfigurationManager _configManager;
  late ErrorHandlerService _errorHandler;

  /// Initialize the retry manager
  void initialize({
    ConfigurationManager? configManager,
    ErrorHandlerService? errorHandler,
  }) {
    _configManager = configManager ?? ConfigurationManager();
    _errorHandler = errorHandler ?? ErrorHandlerService();

    if (kDebugMode) {
      print('[RetryManager] Initialized');
    }
  }

  /// Calculate backoff delay for a given retry attempt number
  /// Formula: delay = min(baseDelay * (multiplier ^ retryCount), maxBackoff)
  /// 
  /// Parameters:
  ///   - attemptNumber: The retry attempt number (0-based, so first retry is 0)
  /// 
  /// Returns: Duration representing the backoff delay
  /// 
  /// Examples:
  ///   - attemptNumber=0: 1 second (1000 * 2^0 = 1000ms)
  ///   - attemptNumber=1: 2 seconds (1000 * 2^1 = 2000ms)
  ///   - attemptNumber=2: 4 seconds (1000 * 2^2 = 4000ms)
  ///   - attemptNumber=10: 60 seconds (capped at maxBackoff)
  Duration calculateBackoffDelay(int attemptNumber) {
    // Validate attempt number
    if (attemptNumber < 0) {
      if (kDebugMode) {
        print('[RetryManager] Invalid attempt number: $attemptNumber, using 0');
      }
      attemptNumber = 0;
    }

    // Get configuration values
    final baseDelayMs = _configManager.getBaseDelayMs();
    final multiplier = _configManager.getBackoffMultiplier();
    final maxBackoffMs = _configManager.getMaxBackoffDelayMs();

    // Calculate exponential backoff: baseDelay * (multiplier ^ attemptNumber)
    final delayMs = (baseDelayMs * _pow(multiplier, attemptNumber)).toInt();

    // Cap at maximum backoff delay
    final cappedDelayMs = delayMs > maxBackoffMs ? maxBackoffMs : delayMs;

    if (kDebugMode) {
      print('[RetryManager] Backoff delay for attempt $attemptNumber: ${cappedDelayMs}ms');
    }

    return Duration(milliseconds: cappedDelayMs);
  }

  /// Execute a function with automatic retry logic
  /// 
  /// Parameters:
  ///   - operation: The async function to execute
  ///   - maxAttempts: Maximum number of retry attempts (default from config)
  ///   - shouldRetry: Optional custom retry decision function
  /// 
  /// Returns: The result of the operation if successful
  /// 
  /// Throws: The last exception if all retries are exhausted
  Future<T> executeWithRetry<T>(
    Future<T> Function() operation, {
    int? maxAttempts,
    bool Function(dynamic)? shouldRetry,
  }) async {
    // Validate and get max attempts
    maxAttempts = _validateMaxAttempts(maxAttempts);

    // Use provided shouldRetry function or default to error handler
    final retryDecision = shouldRetry ?? _errorHandler.shouldRetry;

    dynamic lastError;
    StackTrace? lastStackTrace;

    // Try up to maxAttempts times
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        if (kDebugMode) {
          print('[RetryManager] Executing operation (attempt ${attempt + 1}/$maxAttempts)');
        }

        final result = await operation();

        if (kDebugMode) {
          print('[RetryManager] Operation succeeded on attempt ${attempt + 1}');
        }

        return result;
      } catch (error, stackTrace) {
        lastError = error;
        lastStackTrace = stackTrace;

        if (kDebugMode) {
          print('[RetryManager] Operation failed on attempt ${attempt + 1}: $error');
        }

        // Check if we should retry
        if (!retryDecision(error)) {
          if (kDebugMode) {
            print('[RetryManager] Error is not retryable, throwing immediately');
          }
          rethrow;
        }

        // Check if this was the last attempt
        if (attempt == maxAttempts - 1) {
          if (kDebugMode) {
            print('[RetryManager] All retry attempts exhausted');
          }
          rethrow;
        }

        // Calculate backoff delay and wait
        final backoffDelay = calculateBackoffDelay(attempt);
        if (kDebugMode) {
          print('[RetryManager] Waiting ${backoffDelay.inMilliseconds}ms before retry');
        }

        await Future.delayed(backoffDelay);
      }
    }

    // This should not be reached, but throw last error just in case
    if (lastError != null) {
      if (lastStackTrace != null) {
        throw lastError;
      }
      throw lastError;
    }

    throw Exception('Operation failed after $maxAttempts attempts');
  }

  /// Validate and normalize max attempts value
  /// Returns default from config if invalid
  int _validateMaxAttempts(int? maxAttempts) {
    if (maxAttempts == null) {
      return _configManager.getMaxRetries();
    }

    if (maxAttempts <= 0) {
      if (kDebugMode) {
        print('[RetryManager] Invalid max attempts: $maxAttempts, using default');
      }
      return _configManager.getMaxRetries();
    }

    return maxAttempts;
  }

  /// Helper function for power calculation
  /// Calculates base ^ exponent
  double _pow(double base, int exponent) {
    if (exponent == 0) return 1.0;
    if (exponent < 0) return 1.0 / _pow(base, -exponent);

    double result = 1.0;
    for (int i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }

  /// Get retry configuration for debugging
  Map<String, dynamic> getRetryConfiguration() {
    return {
      'maxRetries': _configManager.getMaxRetries(),
      'baseDelayMs': _configManager.getBaseDelayMs(),
      'backoffMultiplier': _configManager.getBackoffMultiplier(),
      'maxBackoffDelayMs': _configManager.getMaxBackoffDelayMs(),
    };
  }

  /// Calculate backoff delays for all retry attempts (for testing/debugging)
  List<Duration> calculateAllBackoffDelays() {
    final maxAttempts = _configManager.getMaxRetries();
    final delays = <Duration>[];

    for (int i = 0; i < maxAttempts; i++) {
      delays.add(calculateBackoffDelay(i));
    }

    return delays;
  }
}
