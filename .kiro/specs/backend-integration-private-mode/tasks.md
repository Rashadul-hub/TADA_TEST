# Implementation Plan: Backend Integration for TADA Tracking System Private Mode

## Overview

This implementation plan breaks down the backend integration feature into discrete, actionable tasks organized by the 5-phase roadmap. Each task builds incrementally on previous work, with property-based tests validating correctness properties defined in the design document. The implementation uses Dart/Flutter with Riverpod for state management and Dio for HTTP communication.

## Tasks

### Phase 1: Foundation - HTTP Client, Configuration, Error Handling, Audit Logging

- [x] 1. Set up HTTP client service with Dio configuration
  - Create `lib/services/backend/http_client_service.dart`
  - Implement singleton HttpClientService with Dio initialization
  - Add request/response interceptors for auth, logging, and error handling
  - Configure base URL, default timeout, and headers
  - _Requirements: 1.1, 5.1, 15.1_

- [x] 2. Implement configuration manager for timeouts and retries
  - Create `lib/services/backend/configuration_manager.dart`
  - Define timeout constants: GPS (10s), OCR (15s), Visit (30s)
  - Define retry constants: max retries (3), base delay (1s), multiplier (2.0), max backoff (60s)
  - Implement configuration loading from file/environment
  - Implement configuration validation
  - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7, 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7_

- [x] 3. Implement error handler service with user-friendly messages
  - Create `lib/services/backend/error_handler_service.dart`
  - Implement error classification (network, timeout, validation, server, auth, unknown)
  - Implement user-friendly message generation with localization support
  - Implement retry decision logic (no retry for 4xx, retry for 5xx/timeout/network)
  - Implement error logging with context
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7_

- [x] 4. Implement audit logger for compliance tracking
  - Create `lib/services/backend/audit_logger.dart`
  - Implement request logging (endpoint, method, timestamp, officer ID, device ID)
  - Implement response logging (status code, timestamp, response size)
  - Implement error logging (error code, error message, retry count)
  - Implement queue processing logging
  - Implement session logging (save, restore, clear actions)
  - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 15.6, 15.7_

- [x] 5. Checkpoint - Verify foundation services
  - Ensure all foundation services initialize without errors
  - Verify HTTP client can make test requests
  - Verify configuration loads correctly
  - Verify error messages are user-friendly
  - Verify audit logs are written correctly

### Phase 2: Core Services - GPS Verification, OCR Validation, Visit Persistence, Response Parsing

- [x] 6. Create data models for GPS verification request/response
  - Create `lib/models/backend/gps_verification_models.dart`
  - Implement LocationPoint model with latitude, longitude, timestamp
  - Implement GpsVerificationRequest with location points list
  - Implement GeoVerifyOutcome with acceptedDistanceKm, pointCount, verifiedAt, verificationId
  - Implement JSON serialization/deserialization for all models
  - _Requirements: 1.1, 8.1, 8.2, 8.3_

- [x] 7. Implement GPS verification response parser and validator
  - Create `lib/services/backend/gps_response_parser.dart`
  - Implement JSON parsing into GeoVerifyOutcome
  - Implement validation: distance 0-500 km, pointCount > 0, verifiedAt not in future
  - Implement error handling for invalid JSON and missing fields
  - Implement pretty printer for round-trip serialization
  - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7_

- [ ]* 7.1 Write property test for GPS response round-trip
  - **Property 1: GPS Response Round-Trip**
  - **Validates: Requirements 8.1, 8.7, 8.8**
  - Generate random valid GPS responses with varying distances (0-500 km), point counts (1-10000), timestamps
  - Verify parsing then serializing then parsing produces equivalent outcomes

- [ ]* 7.2 Write property test for GPS distance invariant
  - **Property 2: GPS Distance Invariant**
  - **Validates: Requirements 8.4**
  - Generate random distance values (negative, 0, 1-500, >500)
  - Verify validation catches out-of-range values

- [ ]* 7.3 Write property test for GPS point count validation
  - **Property 3: GPS Point Count Validation**
  - **Validates: Requirements 8.5**
  - Generate random point counts (negative, 0, 1-10000)
  - Verify validation catches zero and negative values

- [x] 8. Implement GPS verification service
  - Create `lib/services/backend/gps_verification_service.dart`
  - Implement verifyGpsTrail method calling POST /api/v1/visits/verify-gps
  - Implement response parsing and validation
  - Implement timeout handling (10 seconds)
  - Implement error handling and retry logic
  - Implement audit logging for verification requests
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6_

- [x] 9. Create data models for OCR validation request/response
  - Create `lib/models/backend/ocr_validation_models.dart`
  - Implement OcrValidationRequest with imageBase64, visitId, capturedAt
  - Implement OdometerReading with reading, confidence, extractedAt, extractionId
  - Implement JSON serialization/deserialization for all models
  - _Requirements: 2.1, 9.1, 9.2, 9.3_

- [x] 10. Implement OCR validation response parser and validator
  - Create `lib/services/backend/ocr_response_parser.dart`
  - Implement JSON parsing into OdometerReading
  - Implement validation: reading 0-999999 km, confidence 0-100, extractedAt not in future
  - Implement error handling for invalid JSON and missing fields
  - Implement pretty printer for round-trip serialization
  - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7_

- [ ]* 10.1 Write property test for OCR response round-trip
  - **Property 4: OCR Response Round-Trip**
  - **Validates: Requirements 9.1, 9.7, 9.8**
  - Generate random valid OCR responses with varying readings (0-999999 km), confidence (0-100), timestamps
  - Verify parsing then serializing then parsing produces equivalent readings

- [ ]* 10.2 Write property test for OCR reading invariant
  - **Property 5: OCR Reading Invariant**
  - **Validates: Requirements 9.4**
  - Generate random reading values (negative, 0, 1-999999, >999999)
  - Verify validation catches out-of-range values

- [ ]* 10.3 Write property test for OCR confidence invariant
  - **Property 6: OCR Confidence Invariant**
  - **Validates: Requirements 9.5**
  - Generate random confidence values (negative, 0, 1-100, >100)
  - Verify validation catches out-of-range values

- [x] 11. Implement OCR validation service
  - Create `lib/services/backend/ocr_validation_service.dart`
  - Implement validateOdometerPhoto method calling POST /api/v1/ocr/validate-odometer
  - Implement multipart image upload handling
  - Implement response parsing and validation
  - Implement timeout handling (15 seconds)
  - Implement error handling and retry logic
  - Implement audit logging for OCR requests
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7_

- [x] 12. Create data models for visit submission request/response
  - Create `lib/models/backend/visit_submission_models.dart`
  - Implement VisitSubmissionRequest with all required fields (visitId, officerId, startTime, endTime, startOdometer, endOdometer, gpsDistance, photos, deviceId, appVersion, timestamp, optional notes/exceptionReason)
  - Implement VisitSubmissionResponse with visitId, serverTimestamp, submissionId
  - Implement JSON serialization/deserialization for all models
  - _Requirements: 3.1, 10.1, 10.2, 10.3, 10.4, 10.5, 10.6_

- [x] 13. Implement visit submission payload builder and validator
  - Create `lib/services/backend/visit_payload_builder.dart`
  - Implement buildPayload method constructing VisitSubmissionRequest from Visit object
  - Implement photo encoding (base64 or multipart preparation)
  - Implement payload validation (all required fields present and non-null)
  - Implement payload size checking (50 MB limit)
  - Implement pretty printer for round-trip serialization
  - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7_

- [ ]* 13.1 Write property test for visit payload round-trip
  - **Property 7: Visit Payload Round-Trip**
  - **Validates: Requirements 10.1, 10.7, 10.8**
  - Generate random visits with varying fields, optional fields, photo counts
  - Verify constructing payload then parsing then reconstructing produces equivalent payloads

- [ ]* 13.2 Write property test for visit payload completeness
  - **Property 8: Visit Payload Completeness**
  - **Validates: Requirements 10.1, 10.4**
  - Generate random visits with missing required fields
  - Verify validation catches missing fields and returns specific field names

- [x] 14. Implement visit persistence service
  - Create `lib/services/backend/visit_persistence_service.dart`
  - Implement submitVisit method calling POST /api/v1/visits/submit
  - Implement payload construction and validation
  - Implement response parsing and validation
  - Implement timeout handling (30 seconds)
  - Implement error handling and retry logic
  - Implement audit logging for submission requests
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7_

- [x] 15. Checkpoint - Verify core services
  - Ensure all core services initialize without errors
  - Verify GPS verification service can parse valid responses
  - Verify OCR validation service can parse valid responses
  - Verify visit submission service can construct valid payloads
  - Verify all response validators catch invalid data
  - Verify all services log audit entries

### Phase 3: Offline Support - Connectivity Monitor, Offline Queue, Session Manager

- [ ] 16. Implement connectivity monitor for network state detection
  - Create `lib/services/backend/connectivity_monitor.dart`
  - Implement network connectivity detection using connectivity_plus package
  - Implement onConnectivityChanged stream
  - Implement isOnline getter
  - Implement initialize and dispose methods
  - Implement state change logging
  - _Requirements: 6.1, 6.2, 6.3, 13.1, 13.2, 13.3, 13.4, 13.5, 13.6, 13.7_

- [ ] 17. Create data models for offline queue
  - Create `lib/models/backend/offline_queue_models.dart`
  - Implement QueuedRequest with id, endpoint, method, payload, enqueuedAt, retryCount, lastRetryAt, lastError
  - Implement JSON serialization for persistence
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

- [ ] 18. Implement offline queue manager with FIFO processing
  - Create `lib/services/backend/offline_queue_manager.dart`
  - Implement enqueueRequest method
  - Implement getQueuedRequests method
  - Implement removeFromQueue method
  - Implement clearQueue method
  - Implement processQueue method with FIFO ordering
  - Implement _processNextRequest with retry logic
  - Implement retryFailedRequest method
  - Implement queue size validation (max 100 requests)
  - Implement audit logging for queue operations
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

- [ ]* 18.1 Write property test for FIFO queue processing
  - **Property 15: FIFO Queue Processing**
  - **Validates: Requirements 6.3**
  - Generate random request sequences
  - Enqueue requests and verify processing order matches submission order

- [ ]* 18.2 Write property test for queue size invariant
  - **Property 6 (Offline): Offline Queue Size Invariant**
  - **Validates: Requirements 6.1**
  - Generate random queue operations (enqueue, dequeue, clear)
  - Verify queue size never exceeds 100 requests

- [ ] 19. Create data models for session persistence
  - Create `lib/models/backend/session_models.dart`
  - Implement VisitSession with visitId, officerId, startTime, locationPoints, elapsedSeconds, lastUpdated
  - Implement LocationData model with latitude, longitude, timestamp, accuracy
  - Implement JSON serialization for persistence
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

- [ ] 20. Implement session manager for session persistence
  - Create `lib/services/backend/session_manager.dart`
  - Implement saveSession method persisting to local storage
  - Implement restoreSession method retrieving from local storage
  - Implement clearSession method deleting session data
  - Implement isSessionValid method checking session integrity
  - Implement isSessionExpired method checking 24-hour limit
  - Implement audit logging for session operations
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

- [ ]* 20.1 Write property test for session persistence round-trip
  - **Property 16: Session Persistence Round-Trip**
  - **Validates: Requirements 7.1, 7.5**
  - Generate random sessions with varying location points and elapsed times
  - Verify saving then restoring produces identical session data

- [ ]* 20.2 Write property test for session restoration invariant
  - **Property 17 (Session): Session Restoration Invariant**
  - **Validates: Requirements 7.1, 7.5**
  - Generate random sessions with location points
  - Verify location point count is identical after restoration

- [ ] 21. Implement retry manager with exponential backoff
  - Create `lib/services/backend/retry_manager.dart`
  - Implement calculateBackoffDelay method with exponential formula
  - Implement executeWithRetry method with configurable retry logic
  - Implement backoff delay capping at 60 seconds
  - Implement retry count validation
  - _Requirements: 5.2, 5.3, 5.4, 12.2, 12.3, 12.4, 12.7_

- [ ]* 21.1 Write property test for exponential backoff calculation
  - **Property 12: Exponential Backoff Calculation**
  - **Validates: Requirements 5.2, 12.3, 12.7**
  - Generate random retry attempt numbers
  - Verify backoff delay follows exponential formula and is capped at 60 seconds

- [ ]* 21.2 Write property test for 4xx error no-retry
  - **Property 13: 4xx Error No-Retry**
  - **Validates: Requirements 5.5**
  - Generate random 4xx errors
  - Verify no retry is attempted

- [ ]* 21.3 Write property test for 5xx error retry
  - **Property 14: 5xx Error Retry**
  - **Validates: Requirements 5.6**
  - Generate random 5xx errors
  - Verify retry is attempted with correct backoff

- [ ] 22. Checkpoint - Verify offline support
  - Ensure connectivity monitor detects network changes
  - Ensure offline queue persists requests to local storage
  - Ensure offline queue processes in FIFO order
  - Ensure session manager saves and restores sessions correctly
  - Ensure retry manager calculates backoff correctly

### Phase 4: Integration - BI Verification, State Management, UI Integration

- [x] 23. Implement BI verification service with variance calculation
  - Create `lib/services/backend/bi_verification_service.dart`
  - Implement calculateVariance method (variance = |gpsDistance - odometerDistance| / odometerDistance * 100)
  - Implement isVarianceAcceptable method with configurable threshold (default 15%)
  - Implement submitForVerification method calling POST /api/v1/visits/{id}/verify
  - Implement getVerificationStatus method calling GET /api/v1/visits/{id}/verification-status
  - Implement response parsing and validation
  - Implement audit logging for verification operations
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7_

- [ ]* 23.1 Write property test for variance calculation consistency
  - **Property 9: Variance Calculation Consistency**
  - **Validates: Requirements 4.1**
  - Generate random distance pairs
  - Verify variance calculation is deterministic and consistent

- [ ]* 23.2 Write property test for variance threshold decision
  - **Property 10: Variance Threshold Decision**
  - **Validates: Requirements 4.2, 4.3**
  - Generate random variance values
  - Verify approval decision matches threshold logic

- [ ]* 23.3 Write property test for reimbursement calculation
  - **Property 11: Reimbursement Calculation**
  - **Validates: Requirements 4.7**
  - Generate random distances and rates
  - Verify reimbursement is non-negative and calculated correctly

- [x] 24. Create Riverpod providers for backend services
  - Create `lib/providers/backend_services_provider.dart`
  - Implement httpClientServiceProvider
  - Implement gpsVerificationServiceProvider
  - Implement ocrValidationServiceProvider
  - Implement visitPersistenceServiceProvider
  - Implement biVerificationServiceProvider
  - Implement offlineQueueManagerProvider
  - Implement sessionManagerProvider
  - Implement connectivityProvider as StreamProvider
  - _Requirements: 1.1, 2.1, 3.1, 4.1, 6.1, 7.1_

- [x] 25. Create Riverpod state notifiers for offline queue and session
  - Create `lib/providers/offline_queue_notifier.dart`
  - Implement OfflineQueueNotifier extending StateNotifier<List<QueuedRequest>>
  - Implement enqueue, dequeue, clearQueue methods
  - Implement automatic queue processing on connectivity change
  - Create `lib/providers/session_notifier.dart`
  - Implement VisitSessionNotifier extending StateNotifier<VisitSession?>
  - Implement saveSession, restoreSession, clearSession methods
  - _Requirements: 6.1, 7.1_

- [x] 26. Integrate GPS verification into private visit end screen
  - Modify `lib/screens/private_visits/private_visit_end_screen.dart`
  - Add GPS verification call when user submits end screen
  - Display loading indicator during verification
  - Handle verification success: proceed to verification screen
  - Handle verification timeout: display retry button
  - Handle verification network error: queue for retry
  - Update UI to show accepted distance
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6_

- [x] 27. Integrate OCR validation into odometer photo capture
  - Modify `lib/screens/private_visits/private_visit_start_screen.dart` and `private_visit_end_screen.dart`
  - Add OCR validation call when user captures odometer photo
  - Display loading indicator during OCR processing
  - Handle OCR success: display extracted reading for confirmation
  - Handle OCR failure: allow manual entry
  - Handle OCR timeout: allow manual entry
  - Flag discrepancies > 5% for user confirmation
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7_

- [x] 28. Integrate visit submission into private visit summary screen
  - Modify `lib/screens/private_visits/private_visit_summary_screen.dart`
  - Add visit submission call when user confirms submission
  - Display loading indicator during submission
  - Handle submission success: show confirmation with visit ID
  - Handle submission timeout: display retry button
  - Handle submission network error: queue for retry
  - Display offline indicator if network unavailable
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7_

- [x] 29. Integrate offline queue processing into app lifecycle
  - Modify `lib/main.dart` or app initialization
  - Initialize connectivity monitor on app start
  - Listen to connectivity changes
  - Trigger offline queue processing on online transition
  - Display offline indicator in app bar when offline
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

- [x] 30. Integrate session persistence into app lifecycle
  - Modify `lib/main.dart` or app initialization
  - Save active session when app is backgrounded
  - Restore session when app is resumed
  - Detect unexpected termination and offer session recovery
  - Implement 24-hour session expiration
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

- [x] 31. Checkpoint - Verify integration
  - Ensure GPS verification integrates with end screen
  - Ensure OCR validation integrates with photo capture
  - Ensure visit submission integrates with summary screen
  - Ensure offline queue processes on connectivity change
  - Ensure session persists across app lifecycle

### Phase 5: Testing & Polish - Property-Based Tests, Unit Tests, Integration Tests

- [ ] 32. Write unit tests for error handler service
  - Create `test/services/backend/error_handler_service_test.dart`
  - Test error classification for various error types
  - Test user message generation for each error type
  - Test retry decision logic (4xx no-retry, 5xx retry, timeout retry)
  - Test error logging with context
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7_

- [ ] 33. Write unit tests for configuration manager
  - Create `test/services/backend/configuration_manager_test.dart`
  - Test timeout configuration loading
  - Test retry configuration loading
  - Test default values for invalid configuration
  - Test configuration validation
  - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7, 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7_

- [x] 34. Write unit tests for audit logger
  - Create `test/services/backend/audit_logger_test.dart`
  - Test request logging includes all required fields
  - Test response logging includes all required fields
  - Test error logging includes all required fields
  - Test queue processing logging
  - Test session logging
  - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 15.6, 15.7_

- [ ] 35. Write unit tests for connectivity monitor
  - Create `test/services/backend/connectivity_monitor_test.dart`
  - Test connectivity state detection
  - Test connectivity change stream
  - Test offline indicator display
  - Test state change logging
  - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5, 13.6, 13.7_

- [ ] 36. Write unit tests for session manager
  - Create `test/services/backend/session_manager_test.dart`
  - Test session save and restore
  - Test session validation
  - Test session expiration detection
  - Test session clearing
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

- [ ] 37. Write unit tests for offline queue manager
  - Create `test/services/backend/offline_queue_manager_test.dart`
  - Test enqueue and dequeue operations
  - Test FIFO processing order
  - Test queue size limits
  - Test queue clearing
  - Test retry logic
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

- [ ] 38. Write unit tests for retry manager
  - Create `test/services/backend/retry_manager_test.dart`
  - Test backoff delay calculation
  - Test exponential backoff formula
  - Test backoff delay capping
  - Test retry execution with success
  - Test retry execution with failure
  - _Requirements: 5.2, 5.3, 5.4, 12.2, 12.3, 12.4, 12.7_

- [ ] 39. Write unit tests for BI verification service
  - Create `test/services/backend/bi_verification_service_test.dart`
  - Test variance calculation with various distance pairs
  - Test variance threshold decision
  - Test variance with zero odometer distance (division by zero handling)
  - Test reimbursement calculation
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7_

- [ ] 40. Write integration tests for GPS verification workflow
  - Create `test/integration/gps_verification_integration_test.dart`
  - Test GPS verification with mocked backend
  - Test GPS verification timeout and retry
  - Test GPS verification network error and queuing
  - Test GPS verification response parsing
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6_

- [ ] 41. Write integration tests for OCR validation workflow
  - Create `test/integration/ocr_validation_integration_test.dart`
  - Test OCR validation with mocked backend
  - Test OCR validation timeout and retry
  - Test OCR validation network error and queuing
  - Test OCR validation response parsing
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7_

- [ ] 42. Write integration tests for visit submission workflow
  - Create `test/integration/visit_submission_integration_test.dart`
  - Test visit submission with mocked backend
  - Test visit submission timeout and retry
  - Test visit submission network error and queuing
  - Test visit submission response parsing
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7_

- [ ] 43. Write integration tests for offline queue processing
  - Create `test/integration/offline_queue_integration_test.dart`
  - Test offline queue with connectivity changes
  - Test FIFO processing order
  - Test queue persistence across app restart
  - Test failed request retry
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

- [ ] 44. Write integration tests for session persistence
  - Create `test/integration/session_persistence_integration_test.dart`
  - Test session save and restore across app lifecycle
  - Test session recovery after unexpected termination
  - Test session expiration after 24 hours
  - Test location point preservation
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

- [ ] 45. Write integration tests for end-to-end visit workflow
  - Create `test/integration/end_to_end_visit_workflow_test.dart`
  - Test complete visit workflow: start → active → end → verification → summary
  - Test GPS verification integration
  - Test OCR validation integration
  - Test visit submission integration
  - Test offline handling during workflow
  - _Requirements: 1.1, 2.1, 3.1, 4.1, 6.1, 7.1_

- [ ] 46. Final checkpoint - Ensure all tests pass
  - Run all unit tests and verify passing
  - Run all integration tests and verify passing
  - Run all property-based tests and verify passing
  - Verify code coverage meets minimum threshold (80%)
  - Verify no lint warnings or errors

## Notes

- Tasks marked with `*` are optional property-based tests and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation and early error detection
- Property tests validate universal correctness properties defined in design
- Unit tests validate specific examples and edge cases
- Integration tests validate backend integration with mocked APIs
- All services use Dart/Flutter with Riverpod for state management
- All HTTP communication uses Dio client with interceptors
- All data models implement JSON serialization for API communication
- All operations are logged to audit logger for compliance
