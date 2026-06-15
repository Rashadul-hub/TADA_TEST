# Implementation Plan: Automatic Destination Verification for Mixed Mode PUBLIC Segments

## Overview

This implementation plan breaks down the destination verification feature into discrete coding tasks. The feature monitors GPS position during PUBLIC segments and automatically marks destinations as "REACHED" when users come within 500 meters. Implementation will integrate with existing Visit_Route_Tracker, Location_Service, and Visit_Map_Widget components.

## Tasks

- [ ] 1. Create destination verification data model and database extensions
  - [x] 1.1 Create DestinationVerification data model
    - Create `lib/models/destination_verification.dart`
    - Implement `DestinationVerification` class with all required fields (id, visitId, publicSegmentId, coordinates, timestamps, distances, GPS trail)
    - Add `toMap()` method for Hive serialization
    - Add `fromMap()` factory constructor for deserialization
    - Add validation methods for coordinates (latitude <= 90, longitude <= 180)
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.6, 4.7_

  - [ ]* 1.2 Write property test for DestinationVerification serialization
    - **Property 28: State Persistence Round-trip**
    - **Validates: Requirements 10.4, 10.5**
    - Test that persisting then restoring verification data produces identical state
    - Use `dart_check` with 100 iterations
    - Generate random verification data and verify round-trip consistency

  - [x] 1.3 Extend LocalDatabaseService for verification storage
    - Open `lib/services/core/local_database_service.dart`
    - Add `destination_verifications` Hive box initialization in `init()` method
    - Implement `saveDestinationVerification(DestinationVerification verification)` method
    - Implement `getDestinationVerification(String publicSegmentId)` method
    - Implement `getVerificationsByVisit(String visitId)` method
    - Implement `updateVerificationReached(String publicSegmentId, DateTime timestamp, double actualDistance)` method
    - _Requirements: 4.7, 10.4, 10.5_

  - [ ]* 1.4 Write unit tests for database service extensions
    - Test saving verification record
    - Test retrieving verification by segment ID
    - Test updating verification when REACHED
    - Test querying verifications by visit ID
    - Test error handling for invalid IDs

- [ ] 2. Implement destination verification provider with GPS monitoring
  - [x] 2.1 Create DestinationVerificationState model
    - Create `lib/providers/destination_verification_provider.dart`
    - Implement `DestinationVerificationState` class with fields: destinationLatitude, destinationLongitude, destinationName, isReached, verificationTimestamp, actualDistance, isMonitoring
    - Add `copyWith()` method for immutable state updates
    - Add computed properties: `statusText` and `statusColor`
    - _Requirements: 10.1, 10.2, 10.3_

  - [x] 2.2 Implement DestinationVerificationNotifier core logic
    - In same file, create `DestinationVerificationNotifier extends StateNotifier<DestinationVerificationState>`
    - Implement `startMonitoring({required double destinationLat, required double destinationLng, required String destinationName})` method
    - Implement `stopMonitoring()` method
    - Implement `_onLocationUpdate(LocationData location)` method to handle GPS updates
    - Implement `_checkDestinationReached(LocationData location)` method with 500m threshold check
    - Use `LocationService.calculateDistance()` for distance calculation
    - Apply GPS accuracy filtering (reject points with accuracy > 8m)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 2.1, 2.6, 5.1, 5.2, 5.3, 6.1, 6.2, 6.3_

  - [ ]* 2.3 Write property test for GPS accuracy filtering
    - **Property 1: GPS Accuracy Filtering**
    - **Validates: Requirements 1.5, 8.1, 12.6, 14.4**
    - Test that GPS points with accuracy > 8m are always rejected
    - Generate random GPS locations with poor accuracy (8.1m - 50m)
    - Verify system never marks REACHED with poor accuracy points

  - [ ]* 2.4 Write property test for destination reached threshold
    - **Property 3: Destination Reached Threshold**
    - **Validates: Requirements 2.1, 2.6**
    - Test that distance <= 500m with good accuracy triggers REACHED
    - Generate random destination and current location pairs
    - Verify REACHED is triggered if and only if distance <= 500m AND accuracy < 8m

  - [x] 2.5 Implement destination reached handler
    - In `DestinationVerificationNotifier`, implement `_markDestinationReached(LocationData location)` method
    - Record verification timestamp with millisecond precision
    - Calculate actual distance traveled using `_calculateActualDistance()`
    - Update state to `isReached = true`
    - Call `_persistVerificationData()` to save to database
    - Trigger notification via `NotificationService.showDestinationReached()`
    - Stop distance calculations after REACHED
    - _Requirements: 2.2, 2.3, 2.7, 3.5, 4.2, 4.3, 5.4, 14.3_

  - [ ]* 2.6 Write unit tests for destination reached logic
    - Test that distance within 500m triggers REACHED
    - Test that distance > 500m does not trigger REACHED
    - Test that poor accuracy prevents REACHED
    - Test that timestamp is recorded correctly
    - Test that monitoring stops after REACHED

  - [x] 2.7 Implement GPS trail tracking and distance calculation
    - Implement `_calculateActualDistance(List<LocationData> trail)` method
    - Use `LocationService.calculateTotalDistance()` to sum distances between consecutive points
    - Apply GPS noise filtering (MIN_DISTANCE_THRESHOLD = 12m)
    - Store GPS trail in verification data for HR review
    - _Requirements: 2.3, 4.4, 6.4, 12.2, 12.3, 12.4_

  - [ ]* 2.8 Write property test for GPS noise filtering
    - **Property 34: GPS Noise Filtering**
    - **Validates: Requirements 12.3**
    - Test that movements < 12m are filtered from distance calculation
    - Generate GPS trails with small noise (< 12m between points)
    - Verify calculated distance is minimal due to filtering

  - [x] 2.9 Implement state persistence and restoration
    - Implement `_persistVerificationData()` method to save state to Hive
    - Implement `restoreState()` method to restore state from Hive on app restart
    - Handle persistence failures gracefully (keep in memory, queue for retry)
    - _Requirements: 10.4, 10.5, 10.6, 15.5_

  - [x] 2.10 Subscribe to Visit Route Tracker for GPS updates
    - In `DestinationVerificationNotifier`, add subscription to `visitRouteTrackerProvider`
    - Listen for location updates and call `_onLocationUpdate()` for each update
    - Unsubscribe when monitoring stops
    - Handle subscription failures with retry logic
    - _Requirements: 5.1, 5.2, 5.5, 5.7, 14.1_

  - [ ]* 2.11 Write integration test for GPS tracking integration
    - Test that provider receives location updates from Visit_Route_Tracker
    - Test that subscription is created on monitoring start
    - Test that subscription is cancelled on monitoring stop
    - Test that updates are processed correctly

- [ ] 3. Checkpoint - Verify core verification logic
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 4. Enhance Visit Map Widget with destination marker
  - [x] 4.1 Add destination marker parameters to Visit_Map_Widget
    - Open `lib/widgets/visit_map_widget.dart`
    - Add optional parameters: `destinationLatitude`, `destinationLongitude`, `isDestinationReached`
    - Update constructor and widget signature
    - _Requirements: 7.1, 7.4_

  - [x] 4.2 Implement destination marker rendering
    - Update `_buildMarkers()` method to include destination marker
    - Render blue marker with location icon when `isDestinationReached = false`
    - Render green marker with checkmark icon when `isDestinationReached = true`
    - Add white border to marker for visibility
    - Position marker at exact destination coordinates
    - _Requirements: 3.2, 3.3, 7.1, 7.3_

  - [ ] 4.3 Add route line from current location to destination
    - Update polyline rendering to draw line from current location to destination
    - Use existing polyline style and RDP simplification
    - Show route line only when destination is set
    - _Requirements: 3.6, 7.2, 7.6_

  - [ ]* 4.4 Write widget tests for Visit_Map_Widget enhancements
    - Test destination marker is displayed when coordinates provided
    - Test marker color changes based on isDestinationReached
    - Test route line is drawn to destination
    - Test marker is not displayed when coordinates are null

- [ ] 5. Update Mixed Mode Active Screen for destination verification UI
  - [x] 5.1 Watch destination verification provider state
    - Open `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
    - Add `ref.watch(destinationVerificationProvider)` to build method
    - Store verification state in local variable
    - _Requirements: 11.6_

  - [x] 5.2 Pass destination data to Visit_Map_Widget
    - Update `VisitMapWidget` instantiation to pass destination coordinates
    - Pass `verificationState.destinationLatitude`, `verificationState.destinationLongitude`
    - Pass `verificationState.isReached` as `isDestinationReached`
    - _Requirements: 7.1, 7.4_

  - [x] 5.3 Display REACHED status indicator in UI
    - Add conditional UI widget to show "REACHED" status when `verificationState.isReached = true`
    - Display green checkmark icon with "Destination REACHED" text
    - Use green background color (Colors.green.shade50)
    - Position indicator prominently in UI
    - _Requirements: 3.1, 3.4, 11.6_

  - [x] 5.4 Start destination monitoring on PUBLIC mode start
    - In `_showPublicModeSetupDialog()`, capture destination coordinates when user selects destination
    - After dialog submission, call `ref.read(destinationVerificationProvider.notifier).startMonitoring()`
    - Pass destination coordinates and name to `startMonitoring()`
    - _Requirements: 1.1, 9.4, 9.6_

  - [x] 5.5 Stop monitoring when switching back to PRIVATE mode
    - In mode switch handler, call `ref.read(destinationVerificationProvider.notifier).stopMonitoring()`
    - Preserve REACHED status for current PUBLIC segment
    - _Requirements: 1.6, 2.7, 10.3_

  - [ ] 5.6 Add validation to PUBLIC mode dialog
    - Validate that both current location and destination location are selected
    - Display validation error if destination is not selected
    - Prevent dialog submission until valid
    - _Requirements: 9.5_

  - [ ]* 5.7 Write widget tests for Mixed Mode Active Screen updates
    - Test REACHED status indicator is displayed when destination reached
    - Test destination coordinates are passed to map widget
    - Test monitoring starts on PUBLIC mode start
    - Test monitoring stops on mode switch

- [ ] 6. Extend NotificationService for destination reached alerts
  - [x] 6.1 Implement showDestinationReached notification method
    - Open `lib/services/core/notification_service.dart`
    - Implement `showDestinationReached(String destinationName)` method
    - Trigger haptic feedback with `HapticFeedback.mediumImpact()`
    - Display success notification with message "Destination reached: {destinationName}"
    - Show system tray notification with title "Destination Reached"
    - Use high priority and importance for immediate display
    - _Requirements: 3.5, 11.1, 11.2, 11.3, 11.4_

  - [ ] 6.2 Configure notification channel for destination verification
    - Create Android notification channel: `destination_verification_channel`
    - Set channel name: "Destination Verification"
    - Set channel description: "Notifications for destination arrival"
    - Configure for high importance and priority
    - _Requirements: 11.1, 11.4_

  - [ ]* 6.3 Write unit tests for notification service
    - Test notification is displayed with correct message
    - Test haptic feedback is triggered
    - Test notification includes destination name
    - Test notification channel is configured correctly

- [ ] 7. Implement error handling and edge cases
  - [ ] 7.1 Add GPS service availability check
    - In `DestinationVerificationNotifier.startMonitoring()`, check if GPS service is available
    - Use `Geolocator.checkPermission()` to verify location permissions
    - Display error dialog if GPS unavailable
    - Prevent PUBLIC mode start if GPS not available
    - _Requirements: 15.1_

  - [ ] 7.2 Handle poor GPS accuracy scenarios
    - In `_onLocationUpdate()`, track consecutive poor accuracy points
    - If accuracy > 8m for 60 seconds, notify user to move to open area
    - Display "Waiting for GPS signal..." indicator in UI
    - Continue monitoring and resume when accuracy improves
    - _Requirements: 1.5, 8.1, 15.2_

  - [ ] 7.3 Handle GPS signal loss
    - Detect GPS signal loss (no updates for 30 seconds)
    - Display "Waiting for GPS signal..." indicator
    - Continue monitoring and resume when signal returns
    - _Requirements: 8.7, 15.7_

  - [ ] 7.4 Validate destination coordinates
    - In PUBLIC mode dialog, validate latitude <= 90 and longitude <= 180
    - Display validation error for invalid coordinates
    - Prevent dialog submission with invalid coordinates
    - _Requirements: 15.3_

  - [ ] 7.5 Handle distance calculation failures
    - Wrap distance calculation in try-catch block
    - Log error with context (coordinates, timestamp)
    - Skip current verification cycle and retry on next GPS update
    - _Requirements: 6.7, 15.4_

  - [ ] 7.6 Handle edge case: destination same as current location
    - In `startMonitoring()`, check if destination equals current location (distance < 50m)
    - Mark as REACHED immediately if true
    - Display notification and update UI
    - _Requirements: 15.6_

  - [ ] 7.7 Handle state persistence failures
    - In `_persistVerificationData()`, catch Hive write exceptions
    - Keep state in memory if persistence fails
    - Queue for retry on next state change
    - Display warning notification to user
    - _Requirements: 10.4, 15.4_

  - [ ]* 7.8 Write unit tests for error handling
    - Test GPS unavailable error handling
    - Test poor accuracy notification
    - Test invalid coordinates validation
    - Test distance calculation error recovery
    - Test state persistence failure handling

- [ ] 8. Checkpoint - Verify error handling and edge cases
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 9. Implement backend sync preparation for verification data
  - [ ] 9.1 Create destination verification payload builder
    - Create `lib/services/backend/destination_verification_payload_builder.dart`
    - Implement `buildVerificationPayload(DestinationVerification verification)` method
    - Include all required fields: destination coordinates, verification timestamp, actual distance, GPS trail
    - Include metadata: officer ID, device ID, segment start/end times
    - Convert GPS trail to serializable format
    - _Requirements: 13.1, 13.2, 13.3_

  - [ ] 9.2 Add payload validation
    - Implement `validatePayload(Map<String, dynamic> payload)` method
    - Verify all required fields are present and non-null
    - Verify coordinates are valid (latitude <= 90, longitude <= 180)
    - Verify timestamp is within reasonable range
    - Return validation errors if any
    - _Requirements: 13.4_

  - [ ] 9.3 Integrate with backend sync service
    - Open existing backend sync service (e.g., `lib/services/backend/bi_submission_service.dart`)
    - Add destination verification data to visit submission payload
    - Call `buildVerificationPayload()` for each PUBLIC segment
    - Include verification data in visit JSON
    - _Requirements: 13.1, 13.5_

  - [ ] 9.4 Implement sync retry logic
    - Add retry queue for failed verification data syncs
    - Implement exponential backoff (initial delay: 5 seconds)
    - Retry up to 5 times before marking as failed
    - Store failed payloads in local database for later retry
    - _Requirements: 13.7_

  - [ ]* 9.5 Write unit tests for payload builder
    - Test payload includes all required fields
    - Test payload validation catches missing fields
    - Test payload validation catches invalid coordinates
    - Test GPS trail serialization

  - [ ]* 9.6 Write integration test for backend sync
    - Test verification data is included in visit submission
    - Test retry logic with exponential backoff
    - Test failed syncs are queued for retry

- [ ] 10. Add configuration constants and logging
  - [ ] 10.1 Create configuration constants file
    - Create `lib/config/destination_verification_config.dart`
    - Define constants: DESTINATION_THRESHOLD_METERS (500.0), MAX_ACCEPTABLE_ACCURACY (8.0), MIN_DISTANCE_THRESHOLD (12.0)
    - Define timing constants: POOR_GPS_NOTIFICATION_DELAY (60), GPS_SIGNAL_LOSS_TIMEOUT (30)
    - Define retry constants: MAX_SYNC_RETRY_ATTEMPTS (5), INITIAL_RETRY_DELAY_SECONDS (5)
    - _Requirements: 2.1, 1.5, 12.3, 15.2, 13.7_

  - [ ] 10.2 Add comprehensive logging
    - Add DEBUG logs for GPS updates and distance calculations
    - Add INFO logs for monitoring started/stopped and REACHED events
    - Add WARNING logs for poor GPS accuracy and calculation retries
    - Add ERROR logs for GPS unavailable and persistence failures
    - Include context in all logs (coordinates, timestamps, distances)
    - _Requirements: 6.7, 15.4_

- [ ] 11. Performance optimization
  - [ ] 11.1 Optimize distance calculation performance
    - Verify `LocationService.calculateDistance()` completes in < 10ms
    - Skip distance calculations when `isReached = true`
    - Skip calculations for GPS points with poor accuracy
    - _Requirements: 14.3, 14.7_

  - [ ]* 11.2 Write property test for distance calculation performance
    - **Property 45: Distance Calculation Performance**
    - **Validates: Requirements 14.7**
    - Test that distance calculation completes in < 10 milliseconds
    - Generate random coordinate pairs
    - Measure execution time for each calculation

  - [ ] 11.3 Optimize memory usage
    - Limit GPS trail storage to last 500 points (MAX_GPS_TRAIL_POINTS)
    - Clear old verification data after successful backend sync
    - Use efficient data structures for GPS trail
    - _Requirements: 14.5_

  - [ ] 11.4 Verify no duplicate GPS tracking
    - Confirm that destination monitoring reuses Visit_Route_Tracker updates
    - Verify no additional GPS requests are made
    - Verify no additional background processes are created
    - _Requirements: 14.1, 14.5_

- [ ] 12. Final integration and wiring
  - [ ] 12.1 Register destination verification provider
    - Add `destinationVerificationProvider` to Riverpod provider list
    - Ensure provider is accessible throughout the app
    - Initialize provider on app startup

  - [ ] 12.2 Initialize Hive box on app startup
    - In app initialization, ensure `destination_verifications` Hive box is opened
    - Handle initialization errors gracefully

  - [ ] 12.3 Add provider cleanup on visit end
    - In visit end handler, call `stopMonitoring()` and clear verification state
    - Finalize verification data and prepare for backend sync
    - _Requirements: 10.6, 10.7_

  - [ ] 12.4 Test end-to-end flow
    - Manually test complete flow: start visit → switch to PUBLIC → select destination → move toward destination → verify REACHED → switch to PRIVATE → end visit
    - Verify data is stored correctly in database
    - Verify UI updates correctly at each step
    - Verify notifications are displayed

- [ ] 13. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional testing tasks and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Property-based tests use `dart_check` library with 100 iterations minimum
- Integration tests verify component interactions and external dependencies
- Checkpoints ensure incremental validation and provide opportunities for user feedback
- Implementation uses Dart/Flutter as specified in the design document
- All distance calculations use existing `LocationService` methods for consistency
- GPS tracking reuses existing `Visit_Route_Tracker` to avoid duplicate tracking and save battery
