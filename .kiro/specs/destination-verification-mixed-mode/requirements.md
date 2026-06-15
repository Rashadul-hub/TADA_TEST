# Automatic Destination Verification for Mixed Mode PUBLIC Segments

## Introduction

The TADA Tracking System currently supports Mixed Mode visits where users can switch between PRIVATE and PUBLIC modes. When switching to PUBLIC mode, users provide current location and destination location. This feature specification defines the requirements for automatic destination verification that monitors GPS position in the background and automatically marks the destination as "REACHED" when the user comes within 500 meters of the destination. The system must provide visual confirmation, store verification data for HR, and integrate seamlessly with existing Mixed Mode functionality.

## Glossary

- **Mixed_Mode**: A visit tracking mode that allows switching between PRIVATE and PUBLIC segments during a single visit
- **PUBLIC_Segment**: A portion of a Mixed Mode visit where the user is traveling via public transportation
- **PRIVATE_Segment**: A portion of a Mixed Mode visit where the user is using their own vehicle
- **Destination_Location**: The target location (lat/long + name) selected by user when starting a PUBLIC segment
- **Current_Location**: The starting location (lat/long + name) auto-fetched from GPS when starting a PUBLIC segment
- **Destination_Verification**: Automatic detection that user has reached within 500 meters of destination
- **Verification_Threshold**: The distance threshold (500 meters) used to determine if destination is reached
- **Background_Monitoring**: Continuous GPS position tracking while in PUBLIC mode
- **GPS_Trail**: Collection of GPS coordinates recorded along the route from current to destination location
- **Haversine_Formula**: Mathematical formula for calculating distance between two GPS coordinates on a sphere
- **Verification_Timestamp**: The exact time when destination was marked as reached
- **Actual_Distance**: The total distance traveled from current location to destination based on GPS trail
- **Destination_Marker**: Blue pointer/marker displayed on map at destination location
- **REACHED_Status**: Visual indicator showing that destination has been verified
- **HR_Verification_Data**: Data stored for HR review including coordinates, timestamps, and distances
- **Visit_Route_Tracker**: Existing provider that tracks GPS coordinates during visits
- **Location_Service**: Existing service that provides distance calculation and GPS functionality
- **Visit_Map_Widget**: Existing widget that displays map visualization with route and markers

## Requirements

### Requirement 1: Background GPS Monitoring for PUBLIC Segments

**User Story:** As a field officer in PUBLIC mode, I want the system to continuously monitor my GPS position, so that my progress toward the destination is tracked automatically.

#### Acceptance Criteria

1. WHEN a user switches to PUBLIC mode, THE Background_Monitor SHALL start continuous GPS position monitoring
2. WHILE in PUBLIC mode, THE Background_Monitor SHALL collect GPS coordinates every 5 seconds using existing Visit_Route_Tracker
3. WHEN GPS position is updated, THE System SHALL calculate distance from current position to destination location
4. WHEN distance calculation is performed, THE System SHALL use Haversine_Formula from existing Location_Service
5. WHEN GPS accuracy is poor (> 8 meters), THE System SHALL reject the GPS point and wait for next update
6. WHEN user switches back to PRIVATE mode, THE Background_Monitor SHALL stop destination monitoring but continue route tracking
7. WHEN app is backgrounded, THE Background_Monitor SHALL continue monitoring using existing FlutterBackgroundService

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: WHILE in PUBLIC mode, THE GPS monitoring SHALL always be active (never paused)
2. **Metamorphic property**: IF two users start PUBLIC mode at same location with same destination, THEN their distance calculations SHALL be identical
3. **Error condition**: IF GPS service is unavailable, THEN system SHALL display error message and prompt user to enable location services
4. **Idempotence property**: IF GPS monitoring is started multiple times, THE monitoring state SHALL remain active (no duplicate monitors)

---

### Requirement 2: Automatic Destination Verification with 500m Threshold

**User Story:** As a field officer, I want the system to automatically detect when I reach my destination, so that I don't have to manually mark arrival.

#### Acceptance Criteria

1. WHEN user's GPS position is within 500 meters of destination location, THE Destination_Verifier SHALL automatically mark destination as REACHED
2. WHEN destination is marked as REACHED, THE System SHALL record Verification_Timestamp with millisecond precision
3. WHEN verification occurs, THE System SHALL calculate Actual_Distance traveled from start to destination using GPS_Trail
4. WHEN distance to destination is exactly 500 meters, THE System SHALL mark as REACHED (inclusive threshold)
5. WHEN distance to destination is 501 meters, THE System SHALL NOT mark as REACHED (exclusive beyond threshold)
6. WHEN verification is triggered, THE System SHALL validate GPS accuracy is acceptable (< 8 meters) before marking REACHED
7. WHEN destination is marked REACHED, THE Background_Monitor SHALL stop destination monitoring but continue route tracking

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE verification threshold SHALL always be exactly 500 meters (0.5 km)
2. **Idempotence property**: IF destination is marked REACHED multiple times, THE verification state SHALL remain REACHED with original timestamp
3. **Metamorphic property**: IF user's distance to destination decreases from 600m to 400m, THEN verification SHALL trigger exactly once when crossing 500m threshold
4. **Error condition**: IF GPS accuracy exceeds 8 meters at verification moment, THEN system SHALL wait for better accuracy before marking REACHED
5. **Round-trip property**: FOR ALL GPS coordinates, calculating distance to destination then back SHALL produce consistent results

---

### Requirement 3: Visual Confirmation of Destination Reached

**User Story:** As a field officer, I want to see clear visual confirmation when I reach my destination, so that I know the system has detected my arrival.

#### Acceptance Criteria

1. WHEN destination is marked REACHED, THE System SHALL display checkmark indicator on the UI
2. WHEN PUBLIC mode starts, THE Visit_Map_Widget SHALL display blue Destination_Marker at destination coordinates
3. WHEN destination is REACHED, THE Destination_Marker SHALL change to green checkmark marker
4. WHEN destination is REACHED, THE System SHALL display "REACHED" status text in UI
5. WHEN destination is REACHED, THE System SHALL show notification with message "Destination reached"
6. WHEN user views map, THE System SHALL draw route line from current location to destination location
7. WHEN destination is REACHED, THE System SHALL update map to show completed route with green endpoint

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE Destination_Marker SHALL always be visible on map while in PUBLIC mode
2. **Metamorphic property**: IF two users reach same destination, THEN their visual indicators SHALL be identical
3. **Idempotence property**: IF UI is refreshed multiple times after REACHED, THE visual indicators SHALL remain consistent

---

### Requirement 4: HR Verification Data Storage

**User Story:** As an HR administrator, I want all destination verification data to be stored, so that I can verify employee travel claims and calculate accurate reimbursements.

#### Acceptance Criteria

1. WHEN PUBLIC segment starts, THE Data_Storage_Service SHALL store destination coordinates (latitude, longitude)
2. WHEN destination is REACHED, THE Data_Storage_Service SHALL store Verification_Timestamp
3. WHEN destination is REACHED, THE Data_Storage_Service SHALL store Actual_Distance traveled from GPS_Trail
4. WHEN PUBLIC segment is active, THE Data_Storage_Service SHALL store all GPS coordinates along the route
5. WHEN PUBLIC segment ends, THE Data_Storage_Service SHALL store final odometer reading entered by user
6. WHEN storing verification data, THE System SHALL include metadata: officer ID, device ID, segment start time, segment end time
7. WHEN verification data is stored, THE System SHALL persist to local database for backend sync

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE stored destination coordinates SHALL always match the coordinates selected by user at PUBLIC segment start
2. **Round-trip property**: FOR ALL stored verification data, retrieving from database SHALL produce identical data to what was stored
3. **Invariant property**: THE Verification_Timestamp SHALL always be between segment start time and segment end time
4. **Error condition**: IF database storage fails, THEN system SHALL queue data for retry and notify user
5. **Idempotence property**: IF verification data is stored multiple times, THE database SHALL contain only one record per PUBLIC segment

---

### Requirement 5: Integration with Visit Route Tracker

**User Story:** As a developer, I want destination verification to integrate with existing Visit_Route_Tracker, so that GPS tracking is consistent and efficient.

#### Acceptance Criteria

1. WHEN PUBLIC segment starts, THE Destination_Verifier SHALL subscribe to Visit_Route_Tracker location updates
2. WHEN Visit_Route_Tracker emits new location point, THE Destination_Verifier SHALL receive the update immediately
3. WHEN location update is received, THE Destination_Verifier SHALL calculate distance to destination using Location_Service
4. WHEN destination is REACHED, THE Destination_Verifier SHALL notify Visit_Route_Tracker to update segment status
5. WHEN PUBLIC segment ends, THE Destination_Verifier SHALL unsubscribe from Visit_Route_Tracker updates
6. WHEN app is backgrounded, THE Destination_Verifier SHALL continue receiving updates from background service
7. WHEN GPS point is rejected by Visit_Route_Tracker (poor accuracy), THE Destination_Verifier SHALL skip that point

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE Destination_Verifier SHALL always use same GPS points as Visit_Route_Tracker (no duplicate tracking)
2. **Metamorphic property**: IF Visit_Route_Tracker collects N points, THEN Destination_Verifier SHALL process exactly N points
3. **Error condition**: IF Visit_Route_Tracker is not active, THEN Destination_Verifier SHALL display error and prevent PUBLIC mode start

---

### Requirement 6: Integration with Location Service Distance Calculation

**User Story:** As a developer, I want destination verification to use existing Location_Service distance calculation, so that distance calculations are consistent across the app.

#### Acceptance Criteria

1. WHEN calculating distance to destination, THE Destination_Verifier SHALL use Location_Service.calculateDistance method
2. WHEN calculating distance, THE System SHALL use Haversine_Formula (already implemented in Location_Service)
3. WHEN distance is calculated, THE System SHALL convert result from kilometers to meters for threshold comparison
4. WHEN calculating Actual_Distance traveled, THE System SHALL use Location_Service.calculateTotalDistance method
5. WHEN GPS accuracy filtering is needed, THE System SHALL use Location_Service.MAX_ACCEPTABLE_ACCURACY constant (8 meters)
6. WHEN validating GPS points, THE System SHALL use Location_Service.MIN_DISTANCE_THRESHOLD constant (12 meters)
7. WHEN distance calculation fails, THE System SHALL log error and retry on next GPS update

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE distance calculation SHALL always use Haversine_Formula (no alternative methods)
2. **Round-trip property**: FOR ALL coordinate pairs, calculating distance A→B then B→A SHALL produce identical results
3. **Metamorphic property**: IF two coordinate pairs have same lat/long values, THEN distance calculations SHALL be identical
4. **Error condition**: IF coordinates are invalid (latitude > 90 or longitude > 180), THEN distance calculation SHALL return error

---

### Requirement 7: Integration with Visit Map Widget Visualization

**User Story:** As a field officer, I want to see my destination and progress on the map, so that I can visually track my journey.

#### Acceptance Criteria

1. WHEN PUBLIC segment starts, THE Visit_Map_Widget SHALL display Destination_Marker at destination coordinates
2. WHEN GPS trail is collected, THE Visit_Map_Widget SHALL draw route line from current location toward destination
3. WHEN destination is REACHED, THE Visit_Map_Widget SHALL update Destination_Marker to green checkmark
4. WHEN map is displayed, THE System SHALL show both current location marker (blue navigation icon) and Destination_Marker
5. WHEN user taps "Fit to Screen" button, THE Visit_Map_Widget SHALL zoom to show both current location and destination
6. WHEN route is drawn, THE System SHALL use existing polyline rendering with RDP simplification
7. WHEN destination is REACHED, THE Visit_Map_Widget SHALL highlight the completed route segment

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE Destination_Marker SHALL always be positioned at exact destination coordinates
2. **Idempotence property**: IF map is refreshed multiple times, THE Destination_Marker position SHALL remain unchanged
3. **Metamorphic property**: IF two users select same destination, THEN their Destination_Markers SHALL appear at identical map positions

---

### Requirement 8: Accuracy Requirements and False Positive Prevention

**User Story:** As an HR administrator, I want destination verification to be accurate, so that false positives don't result in incorrect reimbursements.

#### Acceptance Criteria

1. WHEN GPS accuracy exceeds 8 meters, THE System SHALL reject the GPS point and not use it for verification
2. WHEN user passes within 500m of destination but doesn't stop, THE System SHALL still mark as REACHED (proximity-based, not stop-based)
3. WHEN GPS drift causes temporary proximity to destination, THE System SHALL verify with next GPS point before marking REACHED
4. WHEN multiple GPS points indicate proximity to destination, THE System SHALL mark REACHED on first valid point
5. WHEN GPS accuracy is borderline (7-8 meters), THE System SHALL require 2 consecutive points within threshold before marking REACHED
6. WHEN user is exactly at destination (0 meters), THE System SHALL mark as REACHED immediately
7. WHEN GPS signal is lost near destination, THE System SHALL wait for signal recovery before verification

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE GPS accuracy threshold SHALL always be 8 meters (matching Location_Service.MAX_ACCEPTABLE_ACCURACY)
2. **Metamorphic property**: IF user approaches destination from different directions, THEN verification SHALL trigger at same distance threshold
3. **Error condition**: IF GPS accuracy is unavailable, THEN system SHALL reject the point and wait for next update
4. **Idempotence property**: IF verification is triggered multiple times with same GPS data, THE REACHED status SHALL be set only once

---

### Requirement 9: Mixed Mode Dialog Integration

**User Story:** As a field officer, I want destination selection to be part of the PUBLIC mode setup dialog, so that the workflow is seamless.

#### Acceptance Criteria

1. WHEN user clicks "Switch to PUBLIC" button, THE System SHALL display PUBLIC mode setup dialog
2. WHEN dialog opens, THE System SHALL auto-fetch current location using GPS and reverse geocoding
3. WHEN current location is fetched, THE System SHALL display location name and coordinates in dialog
4. WHEN user selects destination location, THE System SHALL store destination coordinates for verification
5. WHEN user submits dialog, THE System SHALL validate both current and destination locations are selected
6. WHEN dialog is submitted, THE System SHALL start destination monitoring immediately
7. WHEN user cancels dialog, THE System SHALL not start PUBLIC segment or destination monitoring

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE dialog SHALL always require both current location and destination location before submission
2. **Error condition**: IF current location fetch fails, THEN dialog SHALL display error and allow manual location selection
3. **Idempotence property**: IF dialog is opened multiple times, THE auto-fetch behavior SHALL be consistent

---

### Requirement 10: Destination Verification State Management

**User Story:** As a developer, I want destination verification state to be managed correctly, so that the system behaves predictably across app lifecycle.

#### Acceptance Criteria

1. WHEN PUBLIC segment starts, THE Destination_State_Manager SHALL initialize verification state with destination coordinates and REACHED=false
2. WHEN destination is marked REACHED, THE Destination_State_Manager SHALL update state to REACHED=true and store timestamp
3. WHEN user switches to PRIVATE mode, THE Destination_State_Manager SHALL preserve REACHED status for current PUBLIC segment
4. WHEN app is backgrounded, THE Destination_State_Manager SHALL persist verification state to local storage
5. WHEN app is resumed, THE Destination_State_Manager SHALL restore verification state from local storage
6. WHEN PUBLIC segment ends, THE Destination_State_Manager SHALL finalize verification data and prepare for backend sync
7. WHEN visit is ended, THE Destination_State_Manager SHALL clear all verification state

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE verification state SHALL always be either REACHED=true or REACHED=false (boolean)
2. **Round-trip property**: FOR ALL verification states, saving to storage then restoring SHALL produce identical state
3. **Idempotence property**: IF state is updated multiple times with same value, THE final state SHALL be unchanged
4. **Error condition**: IF state storage fails, THEN system SHALL keep state in memory and retry storage

---

### Requirement 11: Notification and User Feedback

**User Story:** As a field officer, I want to receive clear notifications when destination is reached, so that I'm aware of the verification.

#### Acceptance Criteria

1. WHEN destination is marked REACHED, THE Notification_Service SHALL display success notification with message "Destination reached"
2. WHEN notification is displayed, THE System SHALL include destination name in notification text
3. WHEN notification is displayed, THE System SHALL play notification sound (if enabled)
4. WHEN notification is displayed, THE System SHALL show notification even if app is backgrounded
5. WHEN user taps notification, THE System SHALL bring app to foreground and show map with REACHED status
6. WHEN destination is REACHED, THE System SHALL update UI immediately without requiring user interaction
7. WHEN verification fails due to GPS error, THE System SHALL display error notification with retry option

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE notification SHALL always be displayed when destination is marked REACHED
2. **Idempotence property**: IF destination is marked REACHED multiple times, THE notification SHALL be displayed only once
3. **Metamorphic property**: IF two users reach same destination, THEN their notifications SHALL have identical text format

---

### Requirement 12: Distance Calculation Accuracy

**User Story:** As an HR administrator, I want distance calculations to be accurate, so that reimbursements are fair and correct.

#### Acceptance Criteria

1. WHEN calculating distance to destination, THE System SHALL use Haversine_Formula with Earth radius = 6371 km
2. WHEN calculating Actual_Distance traveled, THE System SHALL sum distances between consecutive GPS points
3. WHEN calculating distance between points, THE System SHALL filter out GPS noise using MIN_DISTANCE_THRESHOLD (12 meters)
4. WHEN distance is calculated, THE System SHALL round to 2 decimal places for storage
5. WHEN distance is displayed to user, THE System SHALL show in kilometers with 2 decimal places
6. WHEN GPS points have poor accuracy, THE System SHALL exclude them from distance calculation
7. WHEN calculating total distance, THE System SHALL use existing Location_Service.calculateTotalDistance method

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE calculated distance SHALL always be non-negative (>= 0)
2. **Metamorphic property**: IF GPS trail is reversed, THEN total distance SHALL remain identical
3. **Round-trip property**: FOR ALL coordinate pairs, distance A→B SHALL equal distance B→A
4. **Error condition**: IF GPS trail has < 2 points, THEN distance calculation SHALL return 0

---

### Requirement 13: Backend Sync Preparation

**User Story:** As a developer, I want destination verification data to be prepared for backend sync, so that HR can access the data for verification.

#### Acceptance Criteria

1. WHEN PUBLIC segment ends, THE Sync_Preparation_Service SHALL package verification data into sync payload
2. WHEN preparing payload, THE System SHALL include destination coordinates, Verification_Timestamp, Actual_Distance, and GPS_Trail
3. WHEN preparing payload, THE System SHALL include segment metadata: start time, end time, officer ID, device ID
4. WHEN payload is prepared, THE System SHALL validate all required fields are present
5. WHEN payload is ready, THE System SHALL store in local database for backend sync queue
6. WHEN network is available, THE System SHALL sync verification data to backend
7. WHEN sync fails, THE System SHALL queue for retry with exponential backoff

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE sync payload SHALL always contain all required fields (no null values)
2. **Round-trip property**: FOR ALL verification data, preparing payload then parsing SHALL produce identical data
3. **Idempotence property**: IF payload is prepared multiple times, THE final payload SHALL be identical
4. **Error condition**: IF required field is missing, THEN payload preparation SHALL return validation error

---

### Requirement 14: Performance and Battery Optimization

**User Story:** As a field officer, I want destination monitoring to be battery-efficient, so that my device battery lasts throughout the workday.

#### Acceptance Criteria

1. WHEN monitoring destination, THE System SHALL reuse existing GPS updates from Visit_Route_Tracker (no duplicate GPS requests)
2. WHEN calculating distance, THE System SHALL use efficient Haversine_Formula (no expensive API calls)
3. WHEN destination is REACHED, THE System SHALL stop distance calculations to save CPU cycles
4. WHEN GPS accuracy is poor, THE System SHALL skip distance calculation for that point
5. WHEN app is backgrounded, THE System SHALL use existing background service (no additional background processes)
6. WHEN PUBLIC segment is not active, THE System SHALL not perform any destination monitoring
7. WHEN distance calculation is performed, THE System SHALL complete in < 10 milliseconds

#### Acceptance Criteria - Testable Properties

1. **Invariant property**: THE System SHALL never create duplicate GPS tracking sessions
2. **Metamorphic property**: IF two PUBLIC segments have same duration, THEN battery consumption SHALL be identical
3. **Performance property**: FOR ALL distance calculations, execution time SHALL be < 10 milliseconds

---

### Requirement 15: Error Handling and Edge Cases

**User Story:** As a field officer, I want the system to handle errors gracefully, so that destination verification doesn't fail unexpectedly.

#### Acceptance Criteria

1. WHEN GPS service is unavailable, THE System SHALL display error message and prevent PUBLIC mode start
2. WHEN GPS accuracy is consistently poor (> 8 meters for 60 seconds), THE System SHALL notify user to move to open area
3. WHEN destination coordinates are invalid, THE System SHALL display validation error in dialog
4. WHEN distance calculation fails, THE System SHALL log error and retry on next GPS update
5. WHEN app is terminated unexpectedly, THE System SHALL restore verification state on restart
6. WHEN user selects destination same as current location, THE System SHALL mark as REACHED immediately
7. WHEN GPS signal is lost during PUBLIC segment, THE System SHALL continue monitoring and resume when signal returns

#### Acceptance Criteria - Testable Properties

1. **Error condition**: IF GPS service is disabled, THEN PUBLIC mode start SHALL be blocked with error message
2. **Error condition**: IF destination latitude > 90 or longitude > 180, THEN validation SHALL fail
3. **Idempotence property**: IF error handling is triggered multiple times, THE error state SHALL be consistent
4. **Invariant property**: THE System SHALL never mark destination as REACHED without valid GPS confirmation
