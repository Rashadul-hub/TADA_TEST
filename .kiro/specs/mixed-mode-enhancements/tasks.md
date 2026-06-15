# Implementation Plan: Mixed Mode Enhancements

## Overview

This implementation plan addresses critical bugs (GAP 1-6) identified in the gap analysis and adds new features for comprehensive odometer history tracking, visual mode switch markers, and enhanced UI. The plan is organized to fix critical issues first, then implement new features, and finally integrate everything into the app.

## Tasks

### Phase 1: Critical Bug Fixes (GAP 1-6)

- [x] 1. Fix race condition in Active Screen (GAP 4 - CRITICAL)
  - [x] 1.1 Add loading state check to End Visit button
    - Disable "End Visit" button while `_isLoadingOdometer == true`
    - Display CircularProgressIndicator on button during loading
    - Only enable button after `_loadStartOdometer()` completes
    - _Requirements: 1.1, 1.2, 1.3, 1.4_
  
  - [x] 1.2 Add error handling for odometer load failure
    - Display error message if odometer loading fails
    - Keep button disabled on error
    - Add retry mechanism for failed loads
    - _Requirements: 1.5_
  
  - [x]* 1.3 Add logging for odometer loading status
    - Log when odometer loading starts
    - Log when odometer loading completes
    - Log any errors during loading
    - _Requirements: 1.6_

- [x] 2. Add startTime parameter flow (GAP 1 - HIGH)
  - [x] 2.1 Update End Screen to receive and pass startTime
    - Add `startTime` parameter to MixedModeEndScreen constructor
    - Pass `startTime` to Segment Summary Screen navigation
    - _Requirements: 2.1, 2.2_
  
  - [x] 2.2 Update Segment Summary Screen to receive and pass startTime
    - Add `startTime` parameter to constructor
    - Pass `startTime` to Verification Screen navigation
    - _Requirements: 2.3_
  
  - [x] 2.3 Update Verification Screen to receive and pass startTime
    - Add `startTime` parameter to constructor
    - Pass `startTime` to Final Summary Screen navigation
    - _Requirements: 2.4_
  
  - [x] 2.4 Update Final Summary Screen to receive startTime
    - Add `startTime` parameter to constructor
    - Display startTime in ISO 8601 format
    - Calculate and display visit duration
    - _Requirements: 2.5, 2.6_

- [x] 3. Display starting odometer in End Screen (GAP 2 - HIGH)
  - [x] 3.1 Add starting odometer display to End Screen summary card
    - Add "Starting Odometer" row to summary card
    - Format odometer value to 2 decimal places
    - Position above ending odometer input field
    - Use consistent styling with other summary items
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [x] 4. Display distance breakdown in End Screen (GAP 3 - MEDIUM)
  - [x] 4.1 Add distance breakdown card to End Screen
    - Display total private distance with red color indicator
    - Display total public distance with blue color indicator
    - Format distance values to 2 decimal places
    - Verify sum matches total GPS distance
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6_

- [x] 5. Validate minimum distance for mode switches (GAP 5 - MEDIUM)
  - [x] 5.1 Add distance validation to PRIVATE→PUBLIC switch
    - Check if current segment distance >= 0.1 km
    - Display warning message if below threshold
    - Prevent mode switch if validation fails
    - _Requirements: 5.1, 5.3, 5.4, 5.5_
  
  - [x] 5.2 Add distance validation to PUBLIC→PRIVATE switch
    - Check if current segment distance >= 0.1 km
    - Display warning message if below threshold
    - Prevent mode switch if validation fails
    - _Requirements: 5.2, 5.3, 5.4, 5.5_
  
  - [x] 5.3 Allow mode switch when threshold is met
    - Enable switch button when distance >= 0.1 km
    - Clear any previous warning messages
    - _Requirements: 5.6_

- [x] 6. Track GPS coordinates for mode switches (GAP 6 - LOW)
  - [x] 6.1 Capture GPS coordinates for PRIVATE→PUBLIC switches
    - Capture current GPS latitude
    - Capture current GPS longitude
    - Store switch type as PRIVATE_TO_PUBLIC
    - Store timestamp of switch
    - Associate with visit ID
    - _Requirements: 6.1, 6.2, 6.5, 6.6, 6.7_
  
  - [x] 6.2 Capture GPS coordinates for PUBLIC→PRIVATE switches
    - Capture current GPS latitude
    - Capture current GPS longitude
    - Store switch type as PUBLIC_TO_PRIVATE
    - Store timestamp of switch
    - Associate with visit ID
    - _Requirements: 6.3, 6.4, 6.5, 6.6, 6.7_

- [x] 7. Checkpoint - Verify critical bug fixes
  - Ensure all tests pass, ask the user if questions arise.

### Phase 2: New Features - Data Models and Core Functionality

- [x] 8. Create OdometerHistoryEntry model
  - [x] 8.1 Implement OdometerHistoryEntry class
    - Create class with fields: timestamp, odometer, mode, latitude, longitude, eventType
    - Implement toJson() method
    - Implement fromJson() factory constructor
    - Add field validation in constructor
    - _Requirements: 10.5, 10.6, 10.7_
  
  - [ ]* 8.2 Write unit tests for OdometerHistoryEntry
    - Test JSON serialization
    - Test JSON deserialization
    - Test field validation
    - Test timestamp formatting
    - _Requirements: 10.5, 10.6, 10.7_

- [x] 9. Create ModeSwitchMarker model
  - [x] 9.1 Implement ModeSwitchMarker class
    - Create class with fields: latitude, longitude, timestamp, switchType
    - Add constructor with required parameters
    - Add switch type validation (PRIVATE_TO_PUBLIC or PUBLIC_TO_PRIVATE)
    - _Requirements: 7.1, 7.2, 7.3, 7.4_
  
  - [ ]* 9.2 Write unit tests for ModeSwitchMarker
    - Test constructor validation
    - Test switch type validation
    - _Requirements: 7.1, 7.2_

- [x] 10. Update VisitSegment model for odometer history
  - [x] 10.1 Add new fields to VisitSegment model
    - Add optional switchOdometer field
    - Add optional switchLatitude field
    - Add optional switchLongitude field
    - Add optional switchTimestamp field
    - _Requirements: 11.1, 11.2, 11.3, 11.4_
  
  - [x] 10.2 Update VisitSegment serialization methods
    - Update toJson() to include new fields
    - Update fromJson() to parse new fields
    - Update copyWith() to support new fields
    - _Requirements: 11.5, 11.6_
  
  - [ ]* 10.3 Write unit tests for updated VisitSegment
    - Test serialization with new fields
    - Test deserialization with new fields
    - Test backward compatibility (missing fields)
    - Test copyWith with new fields
    - _Requirements: 11.5, 11.6_

- [x] 11. Checkpoint - Verify data models
  - Ensure all tests pass, ask the user if questions arise.

### Phase 3: New Features - UI Enhancements

- [x] 12. Enhance Switch to Public dialog UI
  - [x] 12.1 Update dialog styling with gradient background
    - Add gradient background using purple theme
    - Update spacing to 16-24 pixels between elements
    - Add rounded corners (12px) to input fields
    - Apply purple primary color to icons
    - _Requirements: 8.1, 8.2, 8.3, 8.4_
  
  - [x] 12.2 Add elevated cards and visual hierarchy
    - Use elevated cards with subtle shadows
    - Apply bold font weight to dialog title
    - Use purple primary color for action buttons
    - Add smooth loading animations
    - Ensure consistent text and input alignment
    - _Requirements: 8.5, 8.6, 8.7, 8.8, 8.9_

- [x] 13. Add odometer capture for PUBLIC→PRIVATE switches
  - [x] 13.1 Create odometer input dialog for PUBLIC→PRIVATE
    - Display dialog when switching from PUBLIC to PRIVATE
    - Add odometer input field with validation
    - Validate odometer is positive number
    - Validate odometer is greater than previous reading
    - _Requirements: 9.1, 9.2, 9.3, 9.4_
  
  - [x] 13.2 Store odometer reading with mode switch
    - Store odometer reading on successful validation
    - Associate with current timestamp
    - Display error message on validation failure
    - Prevent switch on validation failure
    - _Requirements: 9.5, 9.6, 9.7_

- [x] 14. Display mode switch markers on map
  - [x] 14.1 Update Visit Map Widget to accept mode switch markers
    - Add modeSwitchMarkers parameter to VisitMapWidget
    - Create _buildModeSwitchMarkers() method
    - Implement _getMarkerIcon() for switch type icons
    - _Requirements: 7.1, 7.2, 7.5_
  
  - [x] 14.2 Render markers with correct styling
    - Display PRIVATE→PUBLIC markers with blue icon
    - Display PUBLIC→PRIVATE markers with red icon
    - Render markers at correct GPS coordinates
    - _Requirements: 7.3, 7.4, 7.7_
  
  - [x] 14.3 Add marker tap interaction
    - Implement _showMarkerInfo() method
    - Display switch type on marker tap
    - Display timestamp on marker tap
    - _Requirements: 7.6_

- [x] 15. Checkpoint - Verify UI enhancements
  - Ensure all tests pass, ask the user if questions arise.

### Phase 4: New Features - Odometer History Implementation

- [x] 16. Implement odometer history storage in Active Screen
  - [x] 16.1 Initialize odometer history on visit start
    - Create empty odometer history list in state
    - Add starting odometer entry with START event type
    - Include GPS coordinates and timestamp
    - _Requirements: 10.1_
  
  - [x] 16.2 Add odometer history entry on PRIVATE→PUBLIC switch
    - Create entry with SWITCH_TO_PUBLIC event type
    - Include odometer reading, GPS coordinates, timestamp
    - Store mode as PRIVATE
    - _Requirements: 10.2_
  
  - [x] 16.3 Add odometer history entry on PUBLIC→PRIVATE switch
    - Create entry with SWITCH_TO_PRIVATE event type
    - Include odometer reading, GPS coordinates, timestamp
    - Store mode as PUBLIC
    - _Requirements: 10.3_
  
  - [x] 16.4 Add odometer history entry on visit end
    - Create entry with END event type
    - Include ending odometer reading, GPS coordinates, timestamp
    - Store mode as PRIVATE
    - _Requirements: 10.4_
  
  - [x] 16.5 Ensure chronological ordering
    - Validate entries are added in chronological order
    - Store timestamps for all entries
    - _Requirements: 10.10_

- [x] 17. Pass odometer history through screen flow
  - [x] 17.1 Pass odometer history from Active Screen to End Screen
    - Add odometerHistory to navigation extras
    - Update End Screen constructor to receive odometerHistory
    - _Requirements: 12.1_
  
  - [x] 17.2 Pass odometer history from End Screen to Segment Summary
    - Add odometerHistory to navigation extras
    - Update Segment Summary constructor to receive odometerHistory
    - _Requirements: 12.2_
  
  - [x] 17.3 Pass odometer history from Segment Summary to Verification
    - Add odometerHistory to navigation extras
    - Update Verification constructor to receive odometerHistory
    - _Requirements: 12.3_
  
  - [x] 17.4 Pass odometer history from Verification to Final Summary
    - Add odometerHistory to navigation extras
    - Update Final Summary constructor to receive odometerHistory
    - _Requirements: 12.4_
  
  - [x] 17.5 Validate odometer history preservation
    - Ensure no data loss during navigation
    - Validate completeness before final submission
    - _Requirements: 12.5, 12.6_

- [x] 18. Display odometer history in Final Summary Screen
  - [x] 18.1 Create odometer history list UI component
    - Display list of all odometer history entries
    - Show timestamp in human-readable format (e.g., "10:30 AM")
    - Show odometer reading for each entry
    - Show mode context (PRIVATE or PUBLIC)
    - _Requirements: 13.1, 13.2, 13.3, 13.4_
  
  - [x] 18.2 Add visual styling and organization
    - Display entries in chronological order
    - Use color coding (red for PRIVATE, blue for PUBLIC)
    - Create expandable section to save screen space
    - _Requirements: 13.5, 13.6, 13.7_

- [x] 19. Checkpoint - Verify odometer history implementation
  - Ensure all tests pass, ask the user if questions arise.

### Phase 5: Backend Integration

- [x] 20. Update Visit Payload Builder for odometer history
  - [x] 20.1 Add odometerHistory parameter to buildMixedModePayload
    - Add required odometerHistory parameter
    - Update method signature
    - _Requirements: 14.1_
  
  - [x] 20.2 Format odometer history for backend submission
    - Convert odometerHistory list to JSON array
    - Include all fields: timestamp, odometer, mode, latitude, longitude, eventType
    - Ensure ISO 8601 timestamp format
    - _Requirements: 14.2_
  
  - [x] 20.3 Add odometer history validation
    - Validate odometerHistory is not empty
    - Validate minimum 2 entries (start and end)
    - Display error on validation failure
    - Prevent submission on validation failure
    - _Requirements: 14.3, 14.4, 14.5_
  
  - [x] 20.4 Add logging for odometer history payload
    - Log odometer history payload for debugging
    - _Requirements: 14.6_
  
  - [x] 20.5 Clear odometer history after successful submission
    - Clear odometer history from local storage on success
    - _Requirements: 14.7_
  
  - [ ]* 20.6 Write integration tests for payload builder
    - Test odometer history inclusion in payload
    - Test validation logic
    - Test JSON formatting
    - _Requirements: 14.1, 14.2, 14.3, 14.4_

- [x] 21. Update route configurations
  - [x] 21.1 Update /mixed-mode-end route
    - Add startTime parameter to route definition
    - Add odometerHistory parameter to route definition
    - Validate required parameters are present
    - _Requirements: 15.1_
  
  - [x] 21.2 Update /mixed-mode-segment-summary route
    - Add startTime parameter to route definition
    - Add odometerHistory parameter to route definition
    - Validate required parameters are present
    - _Requirements: 15.2_
  
  - [x] 21.3 Update /mixed-mode-verification route
    - Add startTime parameter to route definition
    - Add odometerHistory parameter to route definition
    - Validate required parameters are present
    - _Requirements: 15.3_
  
  - [x] 21.4 Update /mixed-mode-final-summary route
    - Add startTime parameter to route definition
    - Add odometerHistory parameter to route definition
    - Validate required parameters are present
    - _Requirements: 15.4_
  
  - [x] 21.5 Add error handling for missing parameters
    - Log error when required parameters are missing
    - Use default values with warning
    - Display error message to user if critical data missing
    - _Requirements: 15.5, 15.6_

- [x] 22. Final checkpoint - Complete integration testing
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation at key milestones
- Phase 1 addresses critical bugs that affect data integrity
- Phase 2-4 implement new features for enhanced tracking
- Phase 5 integrates everything with backend submission
- All odometer readings formatted to 2 decimal places
- Color coding: Red = PRIVATE mode, Blue = PUBLIC mode
- Minimum distance threshold: 0.1 km (100 meters)
