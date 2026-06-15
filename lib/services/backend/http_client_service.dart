import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'audit_logger.dart';

/// Singleton HTTP client service using Dio for backend communication
class HttpClientService {
  // Singleton instance
  static final HttpClientService _instance = HttpClientService._();

  factory HttpClientService() => _instance;

  HttpClientService._();

  late Dio _dio;
  late AuditLogger _auditLogger;

  // Configuration
  static const String baseUrl = 'https://api.tada-tracking.local';
  static const Duration defaultTimeout = Duration(seconds: 30);

  /// Initialize HTTP client with Dio and interceptors
  Future<void> initialize({
    required String sessionToken,
    required String deviceId,
  }) async {
    _auditLogger = AuditLogger();

    // Create Dio instance with base configuration
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: defaultTimeout,
        receiveTimeout: defaultTimeout,
        sendTimeout: defaultTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $sessionToken',
          'X-Device-ID': deviceId,
        },
      ),
    );

    // Setup interceptors
    _setupInterceptors(sessionToken, deviceId);

    if (kDebugMode) {
      print('HttpClientService initialized with base URL: $baseUrl');
    }
  }

  /// Setup request/response interceptors for auth, logging, and error handling
  void _setupInterceptors(String sessionToken, String deviceId) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Log request details
          _auditLogger.logRequest(
            endpoint: options.path,
            method: options.method,
            timestamp: DateTime.now(),
          );

          if (kDebugMode) {
            print('→ ${options.method} ${options.path}');
            print('  Headers: ${options.headers}');
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Log response details
          _auditLogger.logResponse(
            endpoint: response.requestOptions.path,
            statusCode: response.statusCode ?? 0,
            responseSize: response.toString().length,
            timestamp: DateTime.now(),
          );

          if (kDebugMode) {
            print('← ${response.statusCode} ${response.requestOptions.path}');
            print('  Response size: ${response.toString().length} bytes');
          }

          return handler.next(response);
        },
        onError: (error, handler) {
          // Log error details
          _auditLogger.logError(
            endpoint: error.requestOptions.path,
            errorCode: error.type.toString(),
            errorMessage: error.message ?? 'Unknown error',
            statusCode: error.response?.statusCode,
            timestamp: DateTime.now(),
          );

          if (kDebugMode) {
            print('✗ Error on ${error.requestOptions.path}');
            print('  Type: ${error.type}');
            print('  Message: ${error.message}');
          }

          return handler.next(error);
        },
      ),
    );
  }

  /// Make a GET request
  Future<T> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Duration? timeout,
  }) async {
    try {
      final response = await _dio.get<T>(
        endpoint,
        queryParameters: queryParameters,
        options: Options(
          sendTimeout: timeout ?? defaultTimeout,
          receiveTimeout: timeout ?? defaultTimeout,
        ),
      );

      if (response.data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          message: 'Empty response body',
          type: DioExceptionType.unknown,
        );
      }

      return response.data as T;
    } on DioException {
      rethrow;
    } catch (e) {
      throw DioException(
        requestOptions: RequestOptions(path: endpoint),
        message: e.toString(),
        type: DioExceptionType.unknown,
      );
    }
  }

  /// Make a POST request
  Future<T> post<T>(
    String endpoint, {
    required Map<String, dynamic> data,
    Duration? timeout,
  }) async {
    try {
      final response = await _dio.post<T>(
        endpoint,
        data: data,
        options: Options(
          sendTimeout: timeout ?? defaultTimeout,
          receiveTimeout: timeout ?? defaultTimeout,
        ),
      );

      if (response.data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          message: 'Empty response body',
          type: DioExceptionType.unknown,
        );
      }

      return response.data as T;
    } on DioException {
      rethrow;
    } catch (e) {
      throw DioException(
        requestOptions: RequestOptions(path: endpoint),
        message: e.toString(),
        type: DioExceptionType.unknown,
      );
    }
  }

  /// Make a multipart POST request for file uploads
  Future<T> postMultipart<T>(
    String endpoint, {
    required Map<String, dynamic> fields,
    required Map<String, String> files,
    Duration? timeout,
  }) async {
    try {
      final formData = FormData.fromMap(fields);

      // Add files to form data
      for (final entry in files.entries) {
        formData.files.add(
          MapEntry(
            entry.key,
            MultipartFile.fromFileSync(
              entry.value,
              filename: entry.value.split('/').last,
            ),
          ),
        );
      }

      final response = await _dio.post<T>(
        endpoint,
        data: formData,
        options: Options(
          sendTimeout: timeout ?? defaultTimeout,
          receiveTimeout: timeout ?? defaultTimeout,
          contentType: 'multipart/form-data',
        ),
      );

      if (response.data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          message: 'Empty response body',
          type: DioExceptionType.unknown,
        );
      }

      return response.data as T;
    } on DioException {
      rethrow;
    } catch (e) {
      throw DioException(
        requestOptions: RequestOptions(path: endpoint),
        message: e.toString(),
        type: DioExceptionType.unknown,
      );
    }
  }

  /// Get the underlying Dio instance for advanced usage
  Dio get dio => _dio;

  /// Dispose resources
  void dispose() {
    _dio.close();
  }
}
