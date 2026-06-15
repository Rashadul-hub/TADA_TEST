# Backend Integration for TADA Tracking System Private Mode - Technical Design

## Overview

This design document specifies the technical architecture for integrating real backend APIs into the TADA Tracking System's Private Mode. The system currently has production-ready UI with mock data; this design enables replacing mock implementations with real backend calls while maintaining offline-first architecture, robust error handling, and session persistence.

The design focuses on:
- Service layer architecture for backend integration
- HTTP client setup with request/response handling
- Data models for API DTOs and serialization
- Error handling with retry logic and timeout management
- Offline support with FIFO queue management
- State management with Riverpod providers
- Audit logging and compliance tracking

## Architecture

### High-Level System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        UI Layer (Screens)                        │
│  PrivateVisitActiveScreen, PrivateVisitEndScreen, etc.          │
└────────────────────────┬────────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────────┐
│                    State Management (Riverpod)                   │
│  visitRouteTrackerProvider, locationTrackingProvider, etc.      │
└────────────────────────┬────────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────────┐
│                      Service Layer                               │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │ Backend Integration Services                             │   │
│  │ ├─ GpsVerificationService                               │   │
│  │ ├─ OcrValidationService                                 │   │
│  │ ├─ VisitPersistenceService                              │   │
│  │ ├─ BiVerificationService                                │   │
│  │ └─ OfflineQueueManager                                  │   │
│  └──────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │ Cross-Cutting Services                                   │   │
│  │ ├─ HttpClientService (Dio-based)                        │   │
│  │ ├─ ErrorHandlerService                                  │   │
│  │ ├─ RetryManager                                         │   │
│  │ ├─ ConnectivityMonitor                                  │   │
│  │ ├─ SessionManager                                       │   │
│  │ ├─ AuditLogger                                          │   │
│  │ └─ ConfigurationManager                                 │   │
│  └──────────────────────────────────────────────────────────┘   │
└────────────────────────┬────────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────────┐
│                    Data Layer                                    │
│  ├─ Local Storage (Hive/SharedPreferences)                      │
│  ├─ Session Persistence                                         │
│  └─ Offline Queue Storage                                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────────┐
│                    Backend APIs                                  │
│  ├─ GPS Verification Endpoint                                   │
│  ├─ OCR Validation Endpoint                                     │
│  ├─ Visit Submission Endpoint                                   │
│  ├─ BI Verification Endpoint                                    │
│  └─ Session Management Endpoints                                │
└─────────────────────────────────────────────────────────────────┘
```

### Service Layer Design

The service layer is organized into two categories:

**Backend Integration Services** (domain-specific):
- Handle business logic for specific features
- Coordinate with HTTP client and error handling
- Manage request/response parsing and validation
- Implement feature-specific retry and timeout logic

**Cross-Cutting Services** (infrastructure):
- Provide shared functionality across all services
- Handle HTTP communication, error handling, retries
- Manage offline state, connectivity, and queuing
- Provide configuration and audit logging

## Components and Interfaces

### 1. HTTP Client Service

**Purpose**: Centralized HTTP communication with Dio client

**File**: `lib/services/backend/http_client_service.dart`

```dart
class HttpClientService {
  // Singleton instance
  static final HttpClientService _instance = HttpClientService._();
  factory HttpClientService() => _instance;
  
  late Dio _dio;
  
  // Configuration
  static const String baseUrl = 'https://api.tada-tracking.local';
  static const Duration defaultTimeout = Duration(seconds: 30);
  
  // Initialize with interceptors for auth, logging, error handling
  Future<void> initialize({
    required String sessionToken,
    required String deviceId,
  });
  
  // Core HTTP methods
  Future<T> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Duration? timeout,
  });
  
  Future<T> post<T>(
    String endpoint, {
    required Map<String, dynamic> data,
    Duration? timeout,
  });
  
  Future<T> postMultipart<T>(
    String endpoint, {
    required Map<String, dynamic> fields,
    required Map<String, String> files,
    Duration? timeout,
  });
  
  // Interceptors for auth, logging, error handling
  void _setupInterceptors();
}
```

### 2. GPS Verification Service

**Purpose**: Verify GPS trail with backend and retrieve accepted distance

**File**: `lib/services/backend/gps_verification_service.dart`

```dart
class GpsVerificationService {
  final HttpClientService _httpClient;
  final ErrorHandlerService _errorHandler;
  final AuditLogger _auditLogger;
  
  // Endpoint: POST /api/v1/visits/verify-gps
  Future<GeoVerifyOutcome> verifyGpsTrail({
    required List<LocationData> points,
    required String visitId,
    Duration? timeout,
  });
  
  // Response parsing and validation
  GeoVerifyOutcome _parseGeoVerifyResponse(Map<String, dynamic> json);
  void _validateGeoVerifyResponse(GeoVerifyOutcome outcome);
}

class GeoVerifyOutcome {
  final double acceptedDistanceKm;
  final int pointCount;
  final DateTime verifiedAt;
  final String? verificationId;
  
  // Validation: distance 0-500 km, pointCount > 0, verifiedAt not in future
  bool get isValid => 
    acceptedDistanceKm >= 0 && acceptedDistanceKm <= 500 &&
    pointCount > 0 &&
    verifiedAt.isBefore(DateTime.now().add(Duration(seconds: 5)));
}
```

### 3. OCR Validation Service

**Purpose**: Validate odometer photos using backend OCR service

**File**: `lib/services/backend/ocr_validation_service.dart`

```dart
class OcrValidationService {
  final HttpClientService _httpClient;
  final ErrorHandlerService _errorHandler;
  final AuditLogger _auditLogger;
  
  // Endpoint: POST /api/v1/ocr/validate-odometer
  Future<OdometerReading> validateOdometerPhoto({
    required String imagePath,
    required String visitId,
    Duration? timeout,
  });
  
  // Response parsing and validation
  OdometerReading _parseOcrResponse(Map<String, dynamic> json);
  void _validateOcrResponse(OdometerReading reading);
}

class OdometerReading {
  final double reading;
  final double confidence;
  final DateTime extractedAt;
  final String? extractionId;
  
  // Validation: reading 0-999999 km, confidence 0-100, extractedAt not in future
  bool get isValid =>
    reading >= 0 && reading <= 999999 &&
    confidence >= 0 && confidence <= 100 &&
    extractedAt.isBefore(DateTime.now().add(Duration(seconds: 5)));
}
```

### 4. Visit Persistence Service

**Purpose**: Submit visit data to backend database

**File**: `lib/services/backend/visit_persistence_service.dart`

```dart
class VisitPersistenceService {
  final HttpClientService _httpClient;
  final ErrorHandlerService _errorHandler;
  final AuditLogger _auditLogger;
  
  // Endpoint: POST /api/v1/visits/submit
  Future<VisitSubmissionOutcome> submitVisit({
    required VisitSubmissionPayload payload,
    Duration? timeout,
  });
  
  // Payload construction and validation
  VisitSubmissionPayload buildPayload({
    required Visit visit,
    required List<String> photoPaths,
  });
  
  void _validatePayload(VisitSubmissionPayload payload);
}

class VisitSubmissionPayload {
  final String visitId;
  final String officerId;
  final DateTime startTime;
  final DateTime endTime;
  final double startOdometer;
  final double endOdometer;
  final double gpsDistance;
  final List<String> photoBase64;
  final String deviceId;
  final String appVersion;
  final DateTime timestamp;
  final String? notes;
  final String? exceptionReason;
  
  // Validation: all required fields present and non-null
  bool get isValid => visitId.isNotEmpty && officerId.isNotEmpty;
}

class VisitSubmissionOutcome {
  final bool success;
  final String? visitId;
  final DateTime? serverTimestamp;
  final String? errorMessage;
}
```

### 5. BI Verification Service

**Purpose**: Calculate variance and manage BI verification workflow

**File**: `lib/services/backend/bi_verification_service.dart`

```dart
class BiVerificationService {
  final HttpClientService _httpClient;
  final ErrorHandlerService _errorHandler;
  final AuditLogger _auditLogger;
  
  // Calculate variance between GPS and odometer distance
  double calculateVariance({
    required double gpsDistance,
    required double odometerDistance,
  });
  
  // Determine if variance is acceptable (default threshold: 15%)
  bool isVarianceAcceptable({
    required double variance,
    double threshold = 15.0,
  });
  
  // Endpoint: POST /api/v1/visits/{id}/verify
  Future<BiVerificationOutcome> submitForVerification({
    required String visitId,
    required double variance,
    Duration? timeout,
  });
  
  // Endpoint: GET /api/v1/visits/{id}/verification-status
  Future<VerificationStatus> getVerificationStatus({
    required String visitId,
    Duration? timeout,
  });
}

class BiVerificationOutcome {
  final String visitId;
  final bool autoApproved;
  final double? reimbursementAmount;
  final String status; // 'approved', 'rejected', 'pending_review'
  final String? rejectionReason;
}
```

### 6. Offline Queue Manager

**Purpose**: Queue requests when offline and process in FIFO order when online

**File**: `lib/services/backend/offline_queue_manager.dart`

```dart
class OfflineQueueManager {
  final LocalStorageService _storage;
  final ConnectivityMonitor _connectivity;
  final ErrorHandlerService _errorHandler;
  final AuditLogger _auditLogger;
  
  // Queue operations
  Future<void> enqueueRequest(QueuedRequest request);
  Future<List<QueuedRequest>> getQueuedRequests();
  Future<void> removeFromQueue(String requestId);
  Future<void> clearQueue();
  
  // Processing
  Future<void> processQueue();
  Future<void> _processNextRequest();
  
  // Retry management
  Future<void> retryFailedRequest(String requestId);
}

class QueuedRequest {
  final String id;
  final String endpoint;
  final String method; // 'GET', 'POST', 'PUT'
  final Map<String, dynamic> payload;
  final DateTime enqueuedAt;
  final int retryCount;
  final DateTime? lastRetryAt;
  final String? lastError;
}
```

### 7. Error Handler Service

**Purpose**: Centralized error handling with user-friendly messages

**File**: `lib/services/backend/error_handler_service.dart`

```dart
class ErrorHandlerService {
  // Error classification
  ErrorType classifyError(dynamic error);
  
  // User-friendly messages
  String getUserMessage(dynamic error, {String? locale});
  
  // Retry decision
  bool shouldRetry(dynamic error);
  
  // Error logging
  void logError(dynamic error, {String? context});
}

enum ErrorType {
  networkError,
  timeoutError,
  validationError,
  serverError,
  authenticationError,
  unknownError,
}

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
}
```

### 8. Retry Manager

**Purpose**: Implement exponential backoff retry logic

**File**: `lib/services/backend/retry_manager.dart`

```dart
class RetryManager {
  static const int maxRetries = 3;
  static const int baseDelayMs = 1000;
  static const int maxBackoffDelayMs = 60000;
  static const double backoffMultiplier = 2.0;
  
  // Calculate backoff delay for retry attempt
  Duration calculateBackoffDelay(int attemptNumber);
  
  // Execute function with retry logic
  Future<T> executeWithRetry<T>(
    Future<T> Function() operation, {
    int maxAttempts = maxRetries,
    bool Function(dynamic)? shouldRetry,
  });
}
```

### 9. Connectivity Monitor

**Purpose**: Detect network state changes and trigger queue processing

**File**: `lib/services/backend/connectivity_monitor.dart`

```dart
class ConnectivityMonitor {
  // Stream of connectivity changes
  Stream<bool> get onConnectivityChanged;
  
  // Current state
  bool get isOnline;
  
  // Initialize monitoring
  Future<void> initialize();
  
  // Cleanup
  void dispose();
}
```

### 10. Session Manager

**Purpose**: Persist and restore active visit sessions

**File**: `lib/services/backend/session_manager.dart`

```dart
class SessionManager {
  final LocalStorageService _storage;
  final AuditLogger _auditLogger;
  
  // Session operations
  Future<void> saveSession(VisitSession session);
  Future<VisitSession?> restoreSession();
  Future<void> clearSession();
  
  // Session validation
  bool isSessionValid(VisitSession session);
  bool isSessionExpired(VisitSession session);
}

class VisitSession {
  final String visitId;
  final String officerId;
  final DateTime startTime;
  final List<LocationData> locationPoints;
  final int elapsedSeconds;
  final DateTime lastUpdated;
  
  bool get isExpired => 
    DateTime.now().difference(startTime).inHours > 24;
}
```

### 11. Configuration Manager

**Purpose**: Load and manage timeout/retry configuration

**File**: `lib/services/backend/configuration_manager.dart`

```dart
class ConfigurationManager {
  static const Duration gpsVerificationTimeout = Duration(seconds: 10);
  static const Duration ocrValidationTimeout = Duration(seconds: 15);
  static const Duration visitSubmissionTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const int maxQueueSize = 100;
  
  // Load configuration from file or environment
  Future<void> loadConfiguration();
  
  // Get timeout for specific operation
  Duration getTimeout(String operationType);
  
  // Validate configuration
  void validateConfiguration();
}
```

### 12. Audit Logger

**Purpose**: Log all backend interactions for compliance

**File**: `lib/services/backend/audit_logger.dart`

```dart
class AuditLogger {
  // Log request
  void logRequest({
    required String endpoint,
    required String method,
    required String officerId,
    required String deviceId,
  });
  
  // Log response
  void logResponse({
    required String endpoint,
    required int statusCode,
    required int responseSize,
  });
  
  // Log error
  void logError({
    required String endpoint,
    required String errorCode,
    required String errorMessage,
    required int retryCount,
  });
  
  // Log queue processing
  void logQueueProcessing({
    required int queueSize,
    required int processedCount,
  });
  
  // Log session
  void logSession({
    required String sessionId,
    required String action, // 'save', 'restore', 'clear'
    required int dataSize,
  });
}
```

## Data Models

### Request/Response DTOs

All DTOs implement JSON serialization with round-trip validation:

```dart
// GPS Verification Request
class GpsVerificationRequest {
  final List<LocationPoint> points;
  final String visitId;
  final DateTime submittedAt;
  
  Map<String, dynamic> toJson();
  factory GpsVerificationRequest.fromJson(Map<String, dynamic> json);
}

// GPS Verification Response
class GpsVerificationResponse {
  final double acceptedDistanceKm;
  final int pointCount;
  final DateTime verifiedAt;
  final String verificationId;
  
  Map<String, dynamic> toJson();
  factory GpsVerificationResponse.fromJson(Map<String, dynamic> json);
}

// OCR Validation Request
class OcrValidationRequest {
  final String imageBase64;
  final String visitId;
  final DateTime capturedAt;
  
  Map<String, dynamic> toJson();
  factory OcrValidationRequest.fromJson(Map<String, dynamic> json);
}

// OCR Validation Response
class OcrValidationResponse {
  final double reading;
  final double confidence;
  final DateTime extractedAt;
  final String extractionId;
  
  Map<String, dynamic> toJson();
  factory OcrValidationResponse.fromJson(Map<String, dynamic> json);
}

// Visit Submission Request
class VisitSubmissionRequest {
  final String visitId;
  final String officerId;
  final DateTime startTime;
  final DateTime endTime;
  final double startOdometer;
  final double endOdometer;
  final double gpsDistance;
  final List<String> photoBase64;
  final String deviceId;
  final String appVersion;
  final DateTime timestamp;
  final String? notes;
  final String? exceptionReason;
  
  Map<String, dynamic> toJson();
  factory VisitSubmissionRequest.fromJson(Map<String, dynamic> json);
}

// Visit Submission Response
class VisitSubmissionResponse {
  final String visitId;
  final DateTime serverTimestamp;
  final String submissionId;
  
  Map<String, dynamic> toJson();
  factory VisitSubmissionResponse.fromJson(Map<String, dynamic> json);
}
```

## Error Handling

### Error Classification

```
NetworkError
├─ ConnectionError (no internet)
├─ TimeoutError (request exceeded timeout)
└─ DioException (HTTP client error)

ServerError
├─ 5xx errors (server-side failures)
└─ 4xx errors (client-side validation failures)

ValidationError
├─ Missing required fields
├─ Invalid field values
└─ Schema mismatch

AuthenticationError
├─ Invalid session token
├─ Expired session
└─ Insufficient permissions
```

### Retry Strategy

- **4xx errors**: No retry (client error, won't resolve)
- **5xx errors**: Retry with exponential backoff (up to 3 times)
- **Timeout errors**: Retry with exponential backoff (up to 3 times)
- **Network errors**: Retry with exponential backoff (up to 3 times)
- **Validation errors**: No retry (data issue, won't resolve)

### Backoff Calculation

```
Attempt 1: 1 second
Attempt 2: 2 seconds
Attempt 3: 4 seconds
Max: 60 seconds (capped)
```

## Offline Support

### Queue Management

- **Storage**: Local database (Hive) for persistence
- **Order**: FIFO (First-In-First-Out)
- **Max size**: 100 requests
- **Retry**: Failed requests remain in queue for manual retry

### Processing Flow

```
1. Detect online state change
2. Retrieve queued requests from storage
3. Process in FIFO order
4. For each request:
   - Execute with retry logic
   - If success: remove from queue, update UI
   - If failure: keep in queue, notify user
5. Log queue processing details
```

## State Management

### Riverpod Providers

```dart
// Session state
final visitSessionProvider = StateNotifierProvider<VisitSessionNotifier, VisitSession?>(
  (ref) => VisitSessionNotifier(),
);

// Offline queue state
final offlineQueueProvider = StateNotifierProvider<OfflineQueueNotifier, List<QueuedRequest>>(
  (ref) => OfflineQueueNotifier(),
);

// Connectivity state
final connectivityProvider = StreamProvider<bool>(
  (ref) => ConnectivityMonitor().onConnectivityChanged,
);

// GPS verification state
final gpsVerificationProvider = FutureProvider.family<GeoVerifyOutcome, List<LocationData>>(
  (ref, points) async {
    final service = ref.watch(gpsVerificationServiceProvider);
    return service.verifyGpsTrail(points: points);
  },
);

// OCR validation state
final ocrValidationProvider = FutureProvider.family<OdometerReading, String>(
  (ref, imagePath) async {
    final service = ref.watch(ocrValidationServiceProvider);
    return service.validateOdometerPhoto(imagePath: imagePath);
  },
);
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: GPS Response Round-Trip

**For any** valid GPS verification response JSON, parsing then serializing then parsing SHALL produce an equivalent GeoVerifyOutcome object.

**Validates: Requirements 8.1, 8.7, 8.8**

**Test Strategy**: Generate random valid GPS responses with varying distance values (0-500 km), point counts (1-10000), and timestamps. Verify round-trip produces identical outcomes.

### Property 2: GPS Distance Invariant

**For any** GPS verification response, the accepted distance SHALL always be between 0 and 500 km (inclusive).

**Validates: Requirements 8.4**

**Test Strategy**: Generate random distance values and verify validation catches out-of-range values (negative, > 500 km).

### Property 3: GPS Point Count Validation

**For any** GPS verification response, the point count SHALL always be positive (greater than zero).

**Validates: Requirements 8.5**

**Test Strategy**: Generate random point counts and verify validation catches zero and negative values.

### Property 4: OCR Response Round-Trip

**For any** valid OCR validation response JSON, parsing then serializing then parsing SHALL produce an equivalent OdometerReading object.

**Validates: Requirements 9.1, 9.7, 9.8**

**Test Strategy**: Generate random valid OCR responses with varying reading values (0-999999 km), confidence scores (0-100), and timestamps. Verify round-trip produces identical readings.

### Property 5: OCR Reading Invariant

**For any** OCR validation response, the extracted reading SHALL always be between 0 and 999999 km (inclusive).

**Validates: Requirements 9.4**

**Test Strategy**: Generate random reading values and verify validation catches out-of-range values (negative, > 999999 km).

### Property 6: OCR Confidence Invariant

**For any** OCR validation response, the confidence score SHALL always be between 0 and 100 (inclusive).

**Validates: Requirements 9.5**

**Test Strategy**: Generate random confidence values and verify validation catches out-of-range values (negative, > 100).

### Property 7: Visit Payload Round-Trip

**For any** valid visit submission payload, constructing payload then parsing then reconstructing SHALL produce an equivalent payload.

**Validates: Requirements 10.1, 10.7, 10.8**

**Test Strategy**: Generate random visits with varying fields, optional fields, and photo counts. Verify round-trip produces identical payloads.

### Property 8: Visit Payload Completeness

**For any** visit submission, the constructed payload SHALL always contain all required fields (visitId, officerId, startTime, endTime, startOdometer, endOdometer, gpsDistance, photos).

**Validates: Requirements 10.1, 10.4**

**Test Strategy**: Generate random visits and verify all required fields are present in payload. Verify validation catches missing fields.

### Property 9: Variance Calculation Consistency

**For any** pair of GPS and odometer distances, calculating variance twice with identical inputs SHALL produce identical results.

**Validates: Requirements 4.1**

**Test Strategy**: Generate random distance pairs and verify variance calculation is deterministic and consistent.

### Property 10: Variance Threshold Decision

**For any** variance value, the approval decision (approved vs. flagged) SHALL be consistent with the configured threshold (default 15%).

**Validates: Requirements 4.2, 4.3**

**Test Strategy**: Generate random variance values and verify approval decision matches threshold logic.

### Property 11: Reimbursement Calculation

**For any** verified distance and applicable rate, the reimbursement calculation SHALL produce a non-negative amount.

**Validates: Requirements 4.7**

**Test Strategy**: Generate random distances and rates, verify reimbursement is non-negative and calculated correctly.

### Property 12: Exponential Backoff Calculation

**For any** retry attempt number, the calculated backoff delay SHALL increase exponentially and never exceed the maximum (60 seconds).

**Validates: Requirements 5.2, 12.3, 12.7**

**Test Strategy**: Generate random retry attempts and verify backoff delay follows exponential formula and is capped at maximum.

### Property 13: 4xx Error No-Retry

**For any** 4xx HTTP error, the system SHALL NOT attempt retry.

**Validates: Requirements 5.5**

**Test Strategy**: Generate random 4xx errors and verify no retry is attempted.

### Property 14: 5xx Error Retry

**For any** 5xx HTTP error, the system SHALL attempt retry with exponential backoff.

**Validates: Requirements 5.6**

**Test Strategy**: Generate random 5xx errors and verify retry is attempted with correct backoff.

### Property 15: FIFO Queue Processing

**For any** sequence of queued requests, processing order SHALL match submission order (FIFO).

**Validates: Requirements 6.3**

**Test Strategy**: Generate random request sequences, enqueue them, and verify processing order matches FIFO.

### Property 16: Session Persistence Round-Trip

**For any** active visit session, saving then restoring the session SHALL produce identical session data.

**Validates: Requirements 7.1, 7.5**

**Test Strategy**: Generate random sessions with varying location points and elapsed times, verify round-trip produces identical sessions.

### Property 17: Timeout Configuration Validity

**For any** configured timeout value, if the value is zero or negative, the system SHALL use the default timeout value.

**Validates: Requirements 11.5**

**Test Strategy**: Generate random invalid timeout values and verify defaults are used.

### Property 18: Retry Configuration Validity

**For any** configured retry count, if the value is zero or negative, the system SHALL use the default retry count.

**Validates: Requirements 12.6**

**Test Strategy**: Generate random invalid retry counts and verify defaults are used.

### Property 19: Audit Log Completeness

**For any** backend request, the audit log entry SHALL contain all required fields: timestamp, officer ID, device ID, endpoint, and method.

**Validates: Requirements 15.1, 15.7**

**Test Strategy**: Generate random requests and verify audit logs contain all required fields.

### Property 20: Discrepancy Calculation

**For any** pair of OCR-extracted and user-entered odometer readings, the discrepancy percentage calculation SHALL be consistent and accurate.

**Validates: Requirements 2.4**

**Test Strategy**: Generate random reading pairs and verify discrepancy calculation is correct and consistent.

## Testing Strategy

### Unit Tests (Example-Based)

Focus on specific scenarios and edge cases:

- Error message display for various error types
- Timeout handling and retry button appearance
- Offline indicator display
- Session recovery UI
- Queue clearing behavior
- Configuration loading
- Audit logging

### Property-Based Tests

Verify universal properties across generated inputs:

- JSON serialization round-trips (GPS, OCR, Visit payloads)
- Value range validation (distances, confidence, timestamps)
- Exponential backoff calculation
- FIFO queue processing
- Session persistence
- Variance and reimbursement calculations
- Audit log completeness

### Integration Tests

Verify backend integration with mocked APIs:

- GPS verification endpoint integration
- OCR validation endpoint integration
- Visit submission endpoint integration
- BI verification workflow
- Offline queue processing with connectivity changes
- Session persistence across app lifecycle

### Test Configuration

- **Property tests**: Minimum 100 iterations per property
- **Unit tests**: 1-3 representative examples per scenario
- **Integration tests**: 1-2 end-to-end workflows

## Implementation Roadmap

### Phase 1: Foundation (Week 1-2)
- HTTP client service with Dio setup
- Configuration manager
- Error handler service
- Audit logger

### Phase 2: Core Services (Week 3-4)
- GPS verification service
- OCR validation service
- Visit persistence service
- Response parsing and validation

### Phase 3: Offline Support (Week 5-6)
- Connectivity monitor
- Offline queue manager
- Session manager
- Queue processing logic

### Phase 4: Integration (Week 7-8)
- BI verification service
- Retry manager
- State management updates
- UI integration

### Phase 5: Testing & Polish (Week 9-10)
- Property-based tests
- Unit tests
- Integration tests
- Performance optimization

## Deployment Considerations

- **Backward Compatibility**: Mock data fallback for testing
- **Feature Flags**: Enable/disable backend integration per environment
- **Monitoring**: Audit logs for compliance and debugging
- **Rollback**: Session persistence allows graceful degradation
- **Performance**: Offline queue prevents data loss during outages

## Summary

This design provides a comprehensive backend integration architecture that:
- Maintains existing premium UI/UX
- Implements robust error handling and retry logic
- Supports offline-first architecture with FIFO queuing
- Persists sessions across app lifecycle
- Provides audit logging for compliance
- Uses property-based testing for correctness verification
- Scales to handle multiple concurrent requests
- Gracefully degrades when backend is unavailable
