import 'package:flutter/foundation.dart';

/// Service for managing timeout and retry configuration
/// Provides centralized configuration for all backend operations
class ConfigurationManager {
  static final ConfigurationManager _instance = ConfigurationManager._();

  factory ConfigurationManager() => _instance;

  ConfigurationManager._();

  // Timeout constants (in seconds)
  static const Duration gpsVerificationTimeout = Duration(seconds: 10);
  static const Duration ocrValidationTimeout = Duration(seconds: 15);
  static const Duration visitSubmissionTimeout = Duration(seconds: 30);

  // Retry constants
  static const int maxRetries = 3;
  static const int baseDelayMs = 1000; // 1 second
  static const double backoffMultiplier = 2.0;
  static const int maxBackoffDelayMs = 60000; // 60 seconds

  // Queue configuration
  static const int maxQueueSize = 100;

  // Configuration state
  late Duration _gpsTimeout;
  late Duration _ocrTimeout;
  late Duration _visitTimeout;
  late int _maxRetries;
  late int _baseDelay;
  late double _multiplier;
  late int _maxBackoff;
  late int _queueSize;

  bool _isInitialized = false;

  /// Initialize configuration with default values
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    // Load from environment or use defaults
    await _loadConfiguration();
    _validateConfiguration();
    _isInitialized = true;

    if (kDebugMode) {
      print('[ConfigurationManager] Initialized with defaults');
      _printConfiguration();
    }
  }

  /// Load configuration from environment variables or file
  Future<void> _loadConfiguration() async {
    // Load timeout configurations
    _gpsTimeout = gpsVerificationTimeout;
    _ocrTimeout = ocrValidationTimeout;
    _visitTimeout = visitSubmissionTimeout;

    // Load retry configurations
    _maxRetries = maxRetries;
    _baseDelay = baseDelayMs;
    _multiplier = backoffMultiplier;
    _maxBackoff = maxBackoffDelayMs;

    // Load queue configuration
    _queueSize = maxQueueSize;

    // In a real implementation, this would load from:
    // - Environment variables (e.g., GPS_TIMEOUT_SECONDS)
    // - Configuration file (e.g., config.json)
    // - Remote configuration service
  }

  /// Validate all configuration values
  void _validateConfiguration() {
    // Validate timeout values
    if (_gpsTimeout.inMilliseconds <= 0) {
      _gpsTimeout = gpsVerificationTimeout;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid GPS timeout, using default');
      }
    }

    if (_ocrTimeout.inMilliseconds <= 0) {
      _ocrTimeout = ocrValidationTimeout;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid OCR timeout, using default');
      }
    }

    if (_visitTimeout.inMilliseconds <= 0) {
      _visitTimeout = visitSubmissionTimeout;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid Visit timeout, using default');
      }
    }

    // Validate retry values
    if (_maxRetries <= 0) {
      _maxRetries = maxRetries;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid max retries, using default');
      }
    }

    if (_baseDelay <= 0) {
      _baseDelay = baseDelayMs;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid base delay, using default');
      }
    }

    if (_multiplier <= 0) {
      _multiplier = backoffMultiplier;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid backoff multiplier, using default');
      }
    }

    if (_maxBackoff <= 0) {
      _maxBackoff = maxBackoffDelayMs;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid max backoff, using default');
      }
    }

    // Validate queue size
    if (_queueSize <= 0) {
      _queueSize = maxQueueSize;
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid queue size, using default');
      }
    }
  }

  /// Get timeout for specific operation type
  Duration getTimeout(String operationType) {
    switch (operationType.toLowerCase()) {
      case 'gps':
      case 'gps_verification':
      case 'gps_verification_timeout':
        return _gpsTimeout;
      case 'ocr':
      case 'ocr_validation':
      case 'ocr_validation_timeout':
        return _ocrTimeout;
      case 'visit':
      case 'visit_submission':
      case 'visit_submission_timeout':
        return _visitTimeout;
      default:
        if (kDebugMode) {
          print('[ConfigurationManager] Unknown operation type: $operationType, using visit timeout');
        }
        return _visitTimeout;
    }
  }

  /// Get maximum number of retries
  int getMaxRetries() => _maxRetries;

  /// Get base delay for exponential backoff in milliseconds
  int getBaseDelayMs() => _baseDelay;

  /// Get backoff multiplier for exponential backoff
  double getBackoffMultiplier() => _multiplier;

  /// Get maximum backoff delay in milliseconds
  int getMaxBackoffDelayMs() => _maxBackoff;

  /// Get maximum queue size
  int getMaxQueueSize() => _queueSize;

  /// Calculate backoff delay for retry attempt
  /// Formula: min(baseDelay * (multiplier ^ retryCount), maxBackoff)
  int calculateBackoffDelayMs(int retryCount) {
    if (retryCount < 0) {
      return _baseDelay;
    }

    final delay = (_baseDelay * (pow(_multiplier, retryCount))).toInt();
    return delay > _maxBackoff ? _maxBackoff : delay;
  }

  /// Update timeout configuration
  void updateTimeout(String operationType, Duration timeout) {
    if (timeout.inMilliseconds <= 0) {
      if (kDebugMode) {
        print('[ConfigurationManager] Invalid timeout value, ignoring update');
      }
      return;
    }

    switch (operationType.toLowerCase()) {
      case 'gps':
      case 'gps_verification':
        _gpsTimeout = timeout;
        break;
      case 'ocr':
      case 'ocr_validation':
        _ocrTimeout = timeout;
        break;
      case 'visit':
      case 'visit_submission':
        _visitTimeout = timeout;
        break;
      default:
        if (kDebugMode) {
          print('[ConfigurationManager] Unknown operation type: $operationType');
        }
    }

    if (kDebugMode) {
      print('[ConfigurationManager] Updated $operationType timeout to ${timeout.inSeconds}s');
    }
  }

  /// Update retry configuration
  void updateRetryConfig({
    int? maxRetries,
    int? baseDelayMs,
    double? multiplier,
    int? maxBackoffDelayMs,
  }) {
    if (maxRetries != null && maxRetries > 0) {
      _maxRetries = maxRetries;
    }

    if (baseDelayMs != null && baseDelayMs > 0) {
      _baseDelay = baseDelayMs;
    }

    if (multiplier != null && multiplier > 0) {
      _multiplier = multiplier;
    }

    if (maxBackoffDelayMs != null && maxBackoffDelayMs > 0) {
      _maxBackoff = maxBackoffDelayMs;
    }

    if (kDebugMode) {
      print('[ConfigurationManager] Updated retry configuration');
      _printConfiguration();
    }
  }

  /// Print current configuration (debug only)
  void _printConfiguration() {
    if (!kDebugMode) return;

    print('[ConfigurationManager] Current Configuration:');
    print('  GPS Timeout: ${_gpsTimeout.inSeconds}s');
    print('  OCR Timeout: ${_ocrTimeout.inSeconds}s');
    print('  Visit Timeout: ${_visitTimeout.inSeconds}s');
    print('  Max Retries: $_maxRetries');
    print('  Base Delay: ${_baseDelay}ms');
    print('  Backoff Multiplier: $_multiplier');
    print('  Max Backoff: ${_maxBackoff}ms');
    print('  Max Queue Size: $_queueSize');
  }

  /// Check if configuration is initialized
  bool get isInitialized => _isInitialized;

  /// Reset configuration to defaults
  void reset() {
    _gpsTimeout = gpsVerificationTimeout;
    _ocrTimeout = ocrValidationTimeout;
    _visitTimeout = visitSubmissionTimeout;
    _maxRetries = maxRetries;
    _baseDelay = baseDelayMs;
    _multiplier = backoffMultiplier;
    _maxBackoff = maxBackoffDelayMs;
    _queueSize = maxQueueSize;

    if (kDebugMode) {
      print('[ConfigurationManager] Configuration reset to defaults');
    }
  }
}

/// Helper function for power calculation
double pow(double base, int exponent) {
  if (exponent == 0) return 1.0;
  if (exponent < 0) return 1.0 / pow(base, -exponent);

  double result = 1.0;
  for (int i = 0; i < exponent; i++) {
    result *= base;
  }
  return result;
}
