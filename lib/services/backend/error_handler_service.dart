import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'audit_logger.dart';

/// Enum for error types
enum ErrorType {
  networkError,
  timeoutError,
  validationError,
  serverError,
  authenticationError,
  unknownError,
}

/// Custom exception for application errors
class AppException implements Exception {
  final String message;
  final ErrorType type;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppException({
    required this.message,
    required this.type,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => 'AppException($type): $message';
}

/// Service for centralized error handling with user-friendly messages
class ErrorHandlerService {
  static final ErrorHandlerService _instance = ErrorHandlerService._();

  factory ErrorHandlerService() => _instance;

  ErrorHandlerService._();

  late AuditLogger _auditLogger;
  String _currentLocale = 'en';

  /// Initialize the error handler service
  void initialize({String locale = 'en'}) {
    _auditLogger = AuditLogger();
    _currentLocale = locale;

    if (kDebugMode) {
      print('[ErrorHandlerService] Initialized with locale: $_currentLocale');
    }
  }

  /// Set the current locale for error messages
  void setLocale(String locale) {
    _currentLocale = locale;
    if (kDebugMode) {
      print('[ErrorHandlerService] Locale changed to: $_currentLocale');
    }
  }

  /// Classify an error into a specific error type
  ErrorType classifyError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return ErrorType.timeoutError;

        case DioExceptionType.connectionError:
          return ErrorType.networkError;

        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode != null) {
            if (statusCode >= 400 && statusCode < 500) {
              if (statusCode == 401 || statusCode == 403) {
                return ErrorType.authenticationError;
              }
              return ErrorType.validationError;
            } else if (statusCode >= 500) {
              return ErrorType.serverError;
            }
          }
          return ErrorType.unknownError;

        case DioExceptionType.unknown:
          if (error.message?.contains('SocketException') ?? false) {
            return ErrorType.networkError;
          }
          return ErrorType.unknownError;

        default:
          return ErrorType.unknownError;
      }
    }

    if (error is AppException) {
      return error.type;
    }

    return ErrorType.unknownError;
  }

  /// Get user-friendly error message for an error
  String getUserMessage(dynamic error, {String? locale}) {
    final lang = locale ?? _currentLocale;
    final errorType = classifyError(error);

    switch (errorType) {
      case ErrorType.networkError:
        return _getNetworkErrorMessage(lang);

      case ErrorType.timeoutError:
        return _getTimeoutErrorMessage(lang);

      case ErrorType.validationError:
        return _getValidationErrorMessage(error, lang);

      case ErrorType.serverError:
        return _getServerErrorMessage(error, lang);

      case ErrorType.authenticationError:
        return _getAuthenticationErrorMessage(lang);

      case ErrorType.unknownError:
        return _getUnknownErrorMessage(lang);
    }
  }

  /// Get network error message
  String _getNetworkErrorMessage(String locale) {
    switch (locale) {
      case 'es':
        return 'Error de conexión. Por favor, verifica tu conexión a internet.';
      case 'fr':
        return 'Erreur de connexion. Veuillez vérifier votre connexion Internet.';
      default:
        return 'Network connection error. Please check your internet connection.';
    }
  }

  /// Get timeout error message
  String _getTimeoutErrorMessage(String locale) {
    switch (locale) {
      case 'es':
        return 'La solicitud tardó demasiado. Por favor, intenta de nuevo.';
      case 'fr':
        return 'La demande a pris trop de temps. Veuillez réessayer.';
      default:
        return 'Request timed out. Please try again.';
    }
  }

  /// Get validation error message
  String _getValidationErrorMessage(dynamic error, String locale) {
    String details = '';

    if (error is DioException && error.response?.data is Map) {
      final data = error.response!.data as Map;
      if (data.containsKey('message')) {
        details = data['message'].toString();
      } else if (data.containsKey('error')) {
        details = data['error'].toString();
      }
    }

    switch (locale) {
      case 'es':
        return 'Datos inválidos. ${details.isNotEmpty ? 'Detalles: $details' : 'Por favor, verifica los datos ingresados.'}';
      case 'fr':
        return 'Données invalides. ${details.isNotEmpty ? 'Détails: $details' : 'Veuillez vérifier les données saisies.'}';
      default:
        return 'Invalid data. ${details.isNotEmpty ? 'Details: $details' : 'Please check the entered data.'}';
    }
  }

  /// Get server error message
  String _getServerErrorMessage(dynamic error, String locale) {
    int? statusCode;

    if (error is DioException) {
      statusCode = error.response?.statusCode;
    }

    switch (locale) {
      case 'es':
        return 'Error del servidor. Por favor, intenta más tarde o contacta al soporte.${statusCode != null ? ' (Error: $statusCode)' : ''}';
      case 'fr':
        return 'Erreur du serveur. Veuillez réessayer plus tard ou contacter le support.${statusCode != null ? ' (Erreur: $statusCode)' : ''}';
      default:
        return 'Server error. Please try again later or contact support.${statusCode != null ? ' (Error: $statusCode)' : ''}';
    }
  }

  /// Get authentication error message
  String _getAuthenticationErrorMessage(String locale) {
    switch (locale) {
      case 'es':
        return 'Sesión expirada. Por favor, inicia sesión de nuevo.';
      case 'fr':
        return 'Session expirée. Veuillez vous reconnecter.';
      default:
        return 'Session expired. Please log in again.';
    }
  }

  /// Get unknown error message
  String _getUnknownErrorMessage(String locale) {
    switch (locale) {
      case 'es':
        return 'Ocurrió un error inesperado. Por favor, intenta de nuevo.';
      case 'fr':
        return 'Une erreur inattendue s\'est produite. Veuillez réessayer.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Determine if an error should be retried
  bool shouldRetry(dynamic error) {
    if (error is DioException) {
      // Don't retry on 4xx errors (client errors)
      if (error.response?.statusCode != null) {
        final statusCode = error.response!.statusCode!;
        if (statusCode >= 400 && statusCode < 500) {
          return false;
        }
      }

      // Retry on 5xx errors, timeouts, and network errors
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.connectionError:
          return true;

        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          return statusCode != null && statusCode >= 500;

        default:
          return false;
      }
    }

    if (error is AppException) {
      return error.type == ErrorType.serverError ||
          error.type == ErrorType.timeoutError ||
          error.type == ErrorType.networkError;
    }

    return false;
  }

  /// Log an error with context
  void logError(
    dynamic error, {
    String? context,
    String? endpoint,
    int retryCount = 0,
  }) {
    final errorType = classifyError(error);
    String errorCode = errorType.toString().split('.').last;
    String errorMessage = getUserMessage(error);

    int? statusCode;
    if (error is DioException) {
      statusCode = error.response?.statusCode;
    }

    _auditLogger.logError(
      endpoint: endpoint ?? 'unknown',
      errorCode: errorCode,
      errorMessage: errorMessage,
      statusCode: statusCode,
      retryCount: retryCount,
      timestamp: DateTime.now(),
    );

    if (kDebugMode) {
      print('[ErrorHandlerService] Error logged:');
      print('  Type: $errorType');
      print('  Message: $errorMessage');
      if (context != null) {
        print('  Context: $context');
      }
      if (endpoint != null) {
        print('  Endpoint: $endpoint');
      }
      print('  Retry Count: $retryCount');
      if (error is DioException && error.stackTrace != null) {
        print('  Stack Trace: ${error.stackTrace}');
      }
    }
  }

  /// Convert a DioException to an AppException
  AppException toAppException(DioException error) {
    final errorType = classifyError(error);
    final message = getUserMessage(error);

    return AppException(
      message: message,
      type: errorType,
      originalError: error,
      stackTrace: error.stackTrace,
    );
  }

  /// Get error details for debugging
  Map<String, dynamic> getErrorDetails(dynamic error) {
    final errorType = classifyError(error);
    final userMessage = getUserMessage(error);

    final details = <String, dynamic>{
      'errorType': errorType.toString(),
      'userMessage': userMessage,
      'shouldRetry': shouldRetry(error),
      'timestamp': DateTime.now().toIso8601String(),
    };

    if (error is DioException) {
      if (error.response?.statusCode != null) {
        details['statusCode'] = error.response!.statusCode;
      }
      details['dioErrorType'] = error.type.toString();
      details['requestPath'] = error.requestOptions.path;
      details['requestMethod'] = error.requestOptions.method;
      if (error.response?.data != null) {
        details['responseData'] = error.response!.data;
      }
    } else if (error is AppException) {
      details['originalError'] = error.originalError.toString();
    }

    return details;
  }
}
