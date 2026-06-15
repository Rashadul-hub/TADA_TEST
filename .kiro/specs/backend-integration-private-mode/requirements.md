# Backend Integration for TADA Tracking System Private Mode

## Introduction

The TADA Tracking System currently has production-ready UI across all Private Mode screens (Start, Active, End, Verification, Summary) with mock data implementation. This feature specification defines the requirements for replacing mock data with real backend API calls while maintaining the existing UI/UX. The system must handle GPS verification, OCR validation, data persistence, BI verification workflows, error handling, and offline support.

## Glossary

- **Private Mode**: A visit tracking mode where users manually enter odometer readings and capture photos for verification
- **GPS Verification**: Backend validation of GPS trail collected during a visit to determine accepted distance
- **OCR Validation**: Optical Character Recognition processing of odometer photos to extract and validate readings
- **BI Verification**: Business Intelligence verification workflow that reviews and approves/rejects visits
- **Visit**: A tracked journey with start/end times, locations, odometer readings, and photos
- **Odometer Reading**: Manual distance measurement entered by user at start and end of visit
- **Odometer Photo**: Image of vehicle odometer captured at start and end of visit
- **Geo Distance**: Distance calculated from GPS trail collected during visit
- **Variance**: Difference between GPS distance and odometer distance
- **Reimbursement**: Payment calculated based on verified distance and applicable rates
- **Offline Queue**: Local storage of submissions when network is unavailable
- **Session**: Active visit tracking state maintained across app lifecycle
- **Location Point**: Single GPS coordinate with timestamp collected during visit
- **Submission**: Final visit data sent to backend for BI verification

## Requirements

### Requirement 1: GPS Verification API Integration

**User Story:** As a field officer, I want the system to verify my GPS trail with the backend, so that the accepted distance is calculated by the server rather than the client.

#### Acceptance Criteria

1. WHEN a user ends a visit session, THE GPS_Verification_Service SHALL call the backend GPS verification endpoint with collected location points
2. WHEN the backend responds with accepted distance, THE System SHALL store the accepted distance and proceed to the End screen
3. WHEN the GPS verification request times out after 10 seconds, THE System SHALL display a timeout error and offer retry option
4. WHEN the GPS verification request fails due to network error, THE System SHALL display network error message and queue for retry
5. WHEN GPS verification succeeds, THE System SHALL log the verification timestamp and point count for audit purposes
6. WHERE offline mode is active, THE System SHALL queue the GPS verification request and retry when network is available

#### Acceptance Criteria - Testable Properties

1. **Round-trip property**: FOR ALL valid location point lists, submitting to backend and retrieving accepted distance SHALL produce a consistent distance value across multiple calls
2. **Invariant property**: THE accepted distance from backend SHALL be greater than or equal to zero and less than or equal to 500 km
3. **Metamorphic property**: IF two visits have identical location points, THEN their accepted distances from backend SHALL be equal
4. **Error condition**: IF location points list is empty, THEN backend SHALL return error response with descriptive message

---

### Requirement 2: OCR Validation for Odometer Photos

**User Story:** As a field officer, I want the system to validate my odometer photos using OCR, so that the readings are automatically extracted and verified.

#### Acceptance Criteria

1. WHEN a user captures an odometer photo, THE OCR_Validator SHALL send the image to the backend OCR service
2. WHEN OCR processing completes successfully, THE System SHALL extract the odometer reading and display it for user confirmation
3. WHEN OCR processing fails to extract a reading, THE System SHALL display the photo and prompt user to manually enter the reading
4. WHEN the extracted reading differs from user-entered reading by more than 5%, THE System SHALL flag the discrepancy and require user confirmation
5. WHEN OCR validation request times out after 15 seconds, THE System SHALL allow user to proceed with manual entry
6. WHEN the image quality is poor, THE System SHALL display quality warning and suggest retaking the photo
7. WHERE offline mode is active, THE System SHALL queue the OCR validation request and process when network is available

#### Acceptance Criteria - Testable Properties

1. **Round-trip property**: FOR ALL valid odometer photos, uploading to backend and retrieving extracted reading SHALL produce consistent results across multiple submissions
2. **Invariant property**: THE extracted odometer reading SHALL be a positive number between 0 and 999999 km
3. **Error condition**: IF image file is corrupted or invalid format, THEN backend SHALL return error response with specific error code
4. **Metamorphic property**: IF two photos show the same odometer value, THEN OCR extraction SHALL produce equal readings

---

### Requirement 3: Visit Data Persistence to Database

**User Story:** As a system administrator, I want all visit data to be persisted to the database, so that visit history and analytics are available for reporting.

#### Acceptance Criteria

1. WHEN a user submits a visit, THE Visit_Persistence_Service SHALL save all visit data to the backend database including start/end times, locations, odometer readings, photos, and GPS distance
2. WHEN visit data is saved successfully, THE System SHALL return a unique visit ID and confirmation timestamp
3. WHEN database save fails, THE System SHALL display error message and queue the submission for retry
4. WHEN a visit is saved, THE System SHALL store the server timestamp as the authoritative submission time
5. WHEN visit data is persisted, THE System SHALL include all metadata: officer ID, device ID, visit type, and session duration
6. WHEN visit photos are submitted, THE System SHALL store photo references and metadata in database
7. WHERE offline mode is active, THE System SHALL queue the visit submission and persist to database when network is available

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: AFTER visit submission, THE database SHALL contain all submitted fields with no data loss or corruption
2. **Round-trip property**: FOR ALL submitted visits, retrieving the visit from database SHALL return identical data to what was submitted
3. **Idempotence property**: IF the same visit is submitted multiple times with identical data, THE database SHALL contain only one record (duplicate detection)
4. **Error condition**: IF required fields are missing from submission, THEN backend SHALL return validation error with specific field names

---

### Requirement 4: BI Verification Workflow Implementation

**User Story:** As a business intelligence analyst, I want to review and verify submitted visits, so that I can approve or reject them based on business rules.

#### Acceptance Criteria

1. WHEN a visit is submitted, THE BI_Verification_Service SHALL calculate variance between GPS distance and odometer distance
2. WHEN variance is within acceptable threshold (default 15%), THE System SHALL automatically approve the visit
3. WHEN variance exceeds threshold, THE System SHALL flag the visit for manual review by BI team
4. WHEN BI team reviews a flagged visit, THE System SHALL display all relevant data: GPS trail, photos, readings, and variance details
5. WHEN BI team approves a visit, THE System SHALL update visit status to approved and calculate reimbursement amount
6. WHEN BI team rejects a visit, THE System SHALL update visit status to rejected and store rejection reason
7. WHEN a visit is approved, THE System SHALL trigger reimbursement calculation based on verified distance and applicable rates

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE variance calculation SHALL always produce a percentage between 0 and 100
2. **Metamorphic property**: IF two visits have same GPS distance and odometer distance, THEN their variance calculations SHALL be equal
3. **Error condition**: IF odometer distance is zero, THEN variance calculation SHALL handle division by zero gracefully
4. **Idempotence property**: IF BI approval is applied multiple times to same visit, THE visit status SHALL remain approved

---

### Requirement 5: Network Error Handling and Retry Logic

**User Story:** As a field officer, I want the system to handle network errors gracefully, so that I can retry submissions without losing data.

#### Acceptance Criteria

1. WHEN a network request fails, THE Error_Handler SHALL display user-friendly error message indicating the type of failure
2. WHEN a request times out after configured timeout period, THE System SHALL automatically retry up to 3 times with exponential backoff
3. WHEN all retry attempts fail, THE System SHALL queue the request for manual retry and notify user
4. WHEN a user manually retries a failed request, THE System SHALL attempt the request immediately
5. WHEN a request fails with 4xx error (client error), THE System SHALL not retry and display specific error message
6. WHEN a request fails with 5xx error (server error), THE System SHALL retry with exponential backoff
7. WHEN network connectivity is restored, THE System SHALL automatically retry all queued requests

#### Acceptance Criteria - Testable Properties

1. **Idempotence property**: IF a request is retried multiple times, THE final result SHALL be identical to single successful request
2. **Invariant property**: THE retry count SHALL never exceed configured maximum (3 retries)
3. **Metamorphic property**: IF two identical requests fail with same error, THEN retry behavior SHALL be identical
4. **Error condition**: IF timeout value is negative or zero, THEN system SHALL use default timeout value

---

### Requirement 6: Offline Support and Request Queuing

**User Story:** As a field officer working in areas with poor connectivity, I want the system to queue submissions when offline, so that I can submit data when connectivity is restored.

#### Acceptance Criteria

1. WHEN network connectivity is lost, THE Offline_Queue_Manager SHALL detect offline state and queue all pending requests
2. WHEN a user attempts to submit while offline, THE System SHALL display offline indicator and queue the submission
3. WHEN network connectivity is restored, THE Offline_Queue_Manager SHALL automatically process queued requests in FIFO order
4. WHEN processing queued requests, THE System SHALL maintain request order and handle dependencies correctly
5. WHEN a queued request is processed successfully, THE System SHALL remove it from queue and update UI
6. WHEN a queued request fails after retries, THE System SHALL keep it in queue and notify user
7. WHEN user manually clears offline queue, THE System SHALL delete all queued requests and notify user

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE offline queue size SHALL never exceed configured maximum (100 requests)
2. **FIFO property**: FOR ALL queued requests, processing order SHALL match submission order
3. **Idempotence property**: IF offline queue is processed multiple times, THE final state SHALL be identical
4. **Error condition**: IF queue storage is corrupted, THEN system SHALL clear queue and notify user

---

### Requirement 7: Session Persistence Across App Lifecycle

**User Story:** As a field officer, I want my active visit session to persist when the app is backgrounded, so that I don't lose tracking data if the app is closed.

#### Acceptance Criteria

1. WHEN a visit is active and app is backgrounded, THE Session_Manager SHALL preserve all session state including location points and elapsed time
2. WHEN app is resumed, THE System SHALL restore the active session and continue tracking
3. WHEN app is terminated unexpectedly, THE Session_Manager SHALL save session state to local storage
4. WHEN app is restarted after unexpected termination, THE System SHALL detect saved session and offer to resume or discard
5. WHEN user resumes a saved session, THE System SHALL restore all location points and continue from where it left off
6. WHEN user discards a saved session, THE System SHALL delete the session data and start fresh
7. WHEN session is active for more than 24 hours, THE System SHALL prompt user to end session and start new one

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: AFTER session restoration, THE location point count SHALL be identical to pre-termination state
2. **Round-trip property**: FOR ALL active sessions, saving and restoring session state SHALL produce identical session data
3. **Idempotence property**: IF session restoration is attempted multiple times, THE final session state SHALL be identical
4. **Error condition**: IF session data is corrupted, THEN system SHALL clear session and start fresh

---

### Requirement 8: GPS Verification Response Parsing and Validation

**User Story:** As a developer, I want the system to correctly parse and validate GPS verification responses, so that distance calculations are accurate and reliable.

#### Acceptance Criteria

1. WHEN backend returns GPS verification response, THE GPS_Response_Parser SHALL parse JSON response into GeoVerifyOutcome object
2. WHEN response contains invalid JSON, THE Parser SHALL return descriptive error message
3. WHEN response is missing required fields (acceptedDistanceKm, pointCount, verifiedAt), THE Parser SHALL return validation error
4. WHEN acceptedDistanceKm is negative or exceeds 500 km, THE Validator SHALL flag as invalid and reject response
5. WHEN pointCount is zero or negative, THE Validator SHALL flag as invalid and reject response
6. WHEN verifiedAt timestamp is in future, THE Validator SHALL flag as invalid and reject response
7. THE Pretty_Printer SHALL format GeoVerifyOutcome back into valid JSON response format
8. FOR ALL valid GeoVerifyOutcome objects, parsing then printing then parsing SHALL produce equivalent object (round-trip property)

#### Acceptance Criteria - Testable Properties

1. **Round-trip property**: FOR ALL valid GPS verification responses, parsing then printing then parsing SHALL produce equivalent outcome
2. **Invariant property**: THE parsed acceptedDistanceKm SHALL always be between 0 and 500 km
3. **Error condition**: IF response JSON is malformed, THEN parser SHALL return specific JSON parsing error
4. **Metamorphic property**: IF two responses have identical field values, THEN parsing both SHALL produce equal outcomes

---

### Requirement 9: OCR Response Parsing and Validation

**User Story:** As a developer, I want the system to correctly parse and validate OCR responses, so that extracted odometer readings are accurate.

#### Acceptance Criteria

1. WHEN backend returns OCR validation response, THE OCR_Response_Parser SHALL parse JSON response into OdometerReading object
2. WHEN response contains invalid JSON, THE Parser SHALL return descriptive error message
3. WHEN response is missing required fields (reading, confidence, extractedAt), THE Parser SHALL return validation error
4. WHEN reading value is negative or exceeds 999999 km, THE Validator SHALL flag as invalid and reject response
5. WHEN confidence score is not between 0 and 100, THE Validator SHALL flag as invalid and reject response
6. WHEN extractedAt timestamp is in future, THE Validator SHALL flag as invalid and reject response
7. THE Pretty_Printer SHALL format OdometerReading back into valid JSON response format
8. FOR ALL valid OdometerReading objects, parsing then printing then parsing SHALL produce equivalent object (round-trip property)

#### Acceptance Criteria - Testable Properties

1. **Round-trip property**: FOR ALL valid OCR responses, parsing then printing then parsing SHALL produce equivalent reading
2. **Invariant property**: THE parsed reading value SHALL always be between 0 and 999999 km
3. **Invariant property**: THE confidence score SHALL always be between 0 and 100
4. **Error condition**: IF response JSON is malformed, THEN parser SHALL return specific JSON parsing error

---

### Requirement 10: Visit Submission Payload Construction

**User Story:** As a developer, I want the system to correctly construct visit submission payloads, so that all required data is sent to the backend.

#### Acceptance Criteria

1. WHEN preparing visit submission, THE Payload_Builder SHALL include all required fields: visitId, officerId, startTime, endTime, startOdometer, endOdometer, gpsDistance, photos
2. WHEN visit has optional fields (notes, exceptionReason), THE Payload_Builder SHALL include them if present
3. WHEN photo paths are provided, THE Payload_Builder SHALL encode photos as base64 or prepare for multipart upload
4. WHEN constructing payload, THE System SHALL validate all required fields are present and non-null
5. WHEN payload is constructed, THE System SHALL include metadata: deviceId, appVersion, timestamp
6. WHEN payload exceeds size limit (50 MB), THE System SHALL split into multiple requests or compress data
7. THE Pretty_Printer SHALL format Visit submission payload back into valid JSON format
8. FOR ALL valid Visit objects, constructing payload then parsing then reconstructing SHALL produce equivalent payload

#### Acceptance Criteria - Testable Properties

1. **Round-trip property**: FOR ALL valid visits, constructing payload then parsing then reconstructing SHALL produce equivalent visit data
2. **Invariant property**: THE constructed payload SHALL always contain all required fields
3. **Error condition**: IF required field is missing, THEN payload construction SHALL return validation error with field name
4. **Metamorphic property**: IF two visits have identical data, THEN their payloads SHALL be identical

---

### Requirement 11: Timeout Configuration and Management

**User Story:** As a system administrator, I want to configure request timeouts, so that the system behaves appropriately for different network conditions.

#### Acceptance Criteria

1. WHEN system starts, THE Timeout_Manager SHALL load timeout configuration from config file or environment variables
2. WHEN GPS verification request is made, THE System SHALL use GPS_VERIFICATION_TIMEOUT (default 10 seconds)
3. WHEN OCR validation request is made, THE System SHALL use OCR_VALIDATION_TIMEOUT (default 15 seconds)
4. WHEN visit submission request is made, THE System SHALL use VISIT_SUBMISSION_TIMEOUT (default 30 seconds)
5. WHEN timeout value is configured as zero or negative, THE System SHALL use default timeout value
6. WHEN timeout is exceeded, THE System SHALL cancel request and trigger error handling
7. WHEN timeout configuration is updated, THE System SHALL apply new values to subsequent requests

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE configured timeout value SHALL always be positive (greater than zero)
2. **Idempotence property**: IF timeout configuration is loaded multiple times, THE final configuration SHALL be identical
3. **Error condition**: IF timeout configuration file is missing, THEN system SHALL use default timeout values

---

### Requirement 12: Request Retry Configuration and Management

**User Story:** As a system administrator, I want to configure retry behavior, so that the system handles transient failures appropriately.

#### Acceptance Criteria

1. WHEN system starts, THE Retry_Manager SHALL load retry configuration from config file or environment variables
2. WHEN a request fails with retryable error, THE System SHALL retry up to MAX_RETRIES (default 3) times
3. WHEN retrying, THE System SHALL use exponential backoff with base delay of 1 second and multiplier of 2
4. WHEN retry count exceeds maximum, THE System SHALL queue request for manual retry
5. WHEN retry configuration is updated, THE System SHALL apply new values to subsequent requests
6. WHEN max retries is configured as zero or negative, THE System SHALL use default retry count
7. WHEN exponential backoff delay exceeds MAX_BACKOFF_DELAY (default 60 seconds), THE System SHALL cap delay at maximum

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE retry count SHALL never exceed configured maximum
2. **Invariant property**: THE backoff delay SHALL never exceed configured maximum
3. **Idempotence property**: IF retry configuration is loaded multiple times, THE final configuration SHALL be identical
4. **Error condition**: IF retry configuration is invalid, THEN system SHALL use default retry configuration

---

### Requirement 13: Offline State Detection and Management

**User Story:** As a system developer, I want the system to reliably detect offline state, so that appropriate UI and behavior changes are applied.

#### Acceptance Criteria

1. WHEN network connectivity changes, THE Connectivity_Monitor SHALL detect the change and update offline state
2. WHEN device is offline, THE System SHALL display offline indicator in UI
3. WHEN device transitions from offline to online, THE System SHALL update UI and trigger queued request processing
4. WHEN device transitions from online to offline, THE System SHALL display offline notification
5. WHEN offline state is detected, THE System SHALL disable all network-dependent features
6. WHEN online state is detected, THE System SHALL enable all network-dependent features
7. WHEN connectivity monitor detects network change, THE System SHALL log the state change for debugging

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE offline state SHALL be either true or false (boolean)
2. **Idempotence property**: IF offline state is set multiple times to same value, THE final state SHALL be unchanged
3. **Metamorphic property**: IF two devices have identical network conditions, THEN their offline states SHALL be identical

---

### Requirement 14: Error Message Localization and User Feedback

**User Story:** As a field officer, I want error messages to be clear and actionable, so that I can understand what went wrong and how to fix it.

#### Acceptance Criteria

1. WHEN an error occurs, THE Error_Handler SHALL display user-friendly error message in user's language
2. WHEN error is network-related, THE System SHALL suggest checking network connectivity
3. WHEN error is timeout-related, THE System SHALL suggest retrying the request
4. WHEN error is validation-related, THE System SHALL display specific field that failed validation
5. WHEN error is server-related (5xx), THE System SHALL suggest contacting support
6. WHEN error message is displayed, THE System SHALL include retry button if applicable
7. WHEN error is logged, THE System SHALL include technical details for debugging

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE error message SHALL never be empty or null
2. **Metamorphic property**: IF two errors have same error code, THEN their user messages SHALL be identical
3. **Error condition**: IF error message translation is missing, THEN system SHALL display error code as fallback

---

### Requirement 15: Audit Logging for Backend Integration

**User Story:** As a compliance officer, I want all backend interactions to be logged, so that I can audit system behavior and troubleshoot issues.

#### Acceptance Criteria

1. WHEN a backend request is made, THE Audit_Logger SHALL log request details: endpoint, method, timestamp, officer ID
2. WHEN a backend response is received, THE Audit_Logger SHALL log response details: status code, timestamp, response size
3. WHEN a request fails, THE Audit_Logger SHALL log error details: error code, error message, retry count
4. WHEN a request is retried, THE Audit_Logger SHALL log retry attempt number and backoff delay
5. WHEN offline queue is processed, THE Audit_Logger SHALL log queue processing details: queue size, processing timestamp
6. WHEN session is saved or restored, THE Audit_Logger SHALL log session details: session ID, data size, timestamp
7. WHEN audit logs are written, THE System SHALL include timestamp, officer ID, device ID, and app version

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE audit log entry SHALL always contain timestamp and officer ID
2. **Idempotence property**: IF same request is logged multiple times, THE log entries SHALL be identical
3. **Error condition**: IF audit log file is full, THEN system SHALL rotate log file and continue logging

