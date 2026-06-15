# Requirements Document: Mixed Mode Enhancements

## Introduction

This feature enhances the mixed mode visit tracking system by fixing critical bugs identified in the gap analysis, adding visual mode switch markers on maps, improving the UI for mode switching dialogs, capturing odometer readings for all mode switches, and storing comprehensive odometer history for HR and BI analysis.

Mixed mode allows field representatives to switch between PRIVATE (using personal vehicle) and PUBLIC (using public transport) modes during a single visit. The system must accurately track distances, odometer readings, GPS coordinates, and mode switches to ensure proper reimbursement and data analysis.

## Glossary

- **Mixed_Mode**: A visit type where the user can switch between PRIVATE and PUBLIC modes multiple times during a single visit
- **PRIVATE_Mode**: Travel mode using personal vehicle, requires odometer readings
- **PUBLIC_Mode**: Travel mode using public transport (taxi, bus, etc.), requires destination and cost tracking
- **Mode_Switch**: The action of changing from PRIVATE to PUBLIC or PUBLIC to PRIVATE during an active visit
- **Switch_Marker**: A visual indicator on the map showing where a mode switch occurred
- **Odometer_Reading**: The vehicle's odometer value in kilometers at a specific point in time
- **Odometer_History**: A chronological list of all odometer readings captured during a visit with timestamps and mode context
- **Active_Screen**: The screen displayed while a mixed mode visit is in progress
- **End_Screen**: The screen where the user enters the final odometer reading to end the visit
- **Segment_Summary_Screen**: The screen showing distance breakdown by mode after visit ends
- **Verification_Screen**: The screen where the user verifies odometer vs GPS distance variance
- **Final_Summary_Screen**: The screen showing complete visit summary before submission
- **Visit_Map_Widget**: The reusable map component that displays GPS route and markers
- **Gap_Analysis**: The document identifying 6 issues (GAP 1-6) in the current mixed mode implementation
- **Race_Condition**: A timing issue where the odometer value might not be loaded before the user clicks "End Visit"
- **Distance_Breakdown**: The split of total distance into private distance and public distance
- **VisitSegment**: A data model representing a portion of the visit in a specific mode
- **HR_System**: Human Resources system that processes visit data for reimbursement
- **BI_System**: Business Intelligence system that analyzes visit patterns and trends

## Requirements

### Requirement 1: Fix Race Condition in Active Screen

**User Story:** As a field representative, I want the "End Visit" button to be disabled while odometer data is loading, so that I cannot accidentally submit incomplete data.

#### Acceptance Criteria

1. WHEN THE Active_Screen initializes, THE System SHALL set the loading state to true
2. WHILE odometer data is loading, THE System SHALL disable the "End Visit" button
3. WHILE odometer data is loading, THE System SHALL display a loading indicator on the button
4. WHEN odometer data loading completes successfully, THE System SHALL enable the "End Visit" button
5. IF odometer data loading fails, THEN THE System SHALL display an error message and keep the button disabled
6. THE System SHALL log the odometer loading status for debugging purposes

### Requirement 2: Add startTime Parameter Flow

**User Story:** As a field representative, I want to see the visit start time on all summary screens, so that I can verify the complete visit timeline.

#### Acceptance Criteria

1. WHEN THE Active_Screen navigates to End_Screen, THE System SHALL pass the startTime parameter
2. WHEN THE End_Screen navigates to Segment_Summary_Screen, THE System SHALL pass the startTime parameter
3. WHEN THE Segment_Summary_Screen navigates to Verification_Screen, THE System SHALL pass the startTime parameter
4. WHEN THE Verification_Screen navigates to Final_Summary_Screen, THE System SHALL pass the startTime parameter
5. THE System SHALL display the startTime in ISO 8601 format on all summary screens
6. THE System SHALL calculate duration using startTime and current time for display purposes

### Requirement 3: Display Starting Odometer in End Screen

**User Story:** As a field representative, I want to see the starting odometer reading on the End Screen, so that I can verify it before entering the ending odometer.

#### Acceptance Criteria

1. WHEN THE End_Screen loads, THE System SHALL display the starting odometer reading in the summary card
2. THE System SHALL format the starting odometer reading to 2 decimal places
3. THE System SHALL display the starting odometer reading with the label "Starting Odometer"
4. THE System SHALL display the starting odometer reading above the ending odometer input field
5. THE System SHALL use consistent styling with other summary card items

### Requirement 4: Display Distance Breakdown in End Screen

**User Story:** As a field representative, I want to see the private and public distance breakdown on the End Screen, so that I can verify mode tracking before ending the visit.

#### Acceptance Criteria

1. WHEN THE End_Screen loads, THE System SHALL display the total private distance in kilometers
2. WHEN THE End_Screen loads, THE System SHALL display the total public distance in kilometers
3. THE System SHALL format distance values to 2 decimal places
4. THE System SHALL display private distance with a red color indicator
5. THE System SHALL display public distance with a blue color indicator
6. THE System SHALL display the sum of private and public distances matching the total GPS distance

### Requirement 5: Validate Minimum Distance for Mode Switches

**User Story:** As a field representative, I want to be prevented from switching modes without traveling a minimum distance, so that I don't create meaningless segments.

#### Acceptance Criteria

1. WHEN a user attempts to switch from PRIVATE to PUBLIC, THE System SHALL check if the current segment distance is at least 0.1 km
2. WHEN a user attempts to switch from PUBLIC to PRIVATE, THE System SHALL check if the current segment distance is at least 0.1 km
3. IF the current segment distance is less than 0.1 km, THEN THE System SHALL display a warning message
4. IF the current segment distance is less than 0.1 km, THEN THE System SHALL prevent the mode switch
5. THE System SHALL display the warning message "Please travel at least 100 meters before switching modes"
6. THE System SHALL allow the mode switch when the minimum distance threshold is met

### Requirement 6: Track GPS Coordinates for Mode Switches

**User Story:** As a field representative, I want the system to automatically record GPS coordinates when I switch modes, so that mode switch locations are tracked for analysis.

#### Acceptance Criteria

1. WHEN a user switches from PRIVATE to PUBLIC, THE System SHALL capture the current GPS latitude
2. WHEN a user switches from PRIVATE to PUBLIC, THE System SHALL capture the current GPS longitude
3. WHEN a user switches from PUBLIC to PRIVATE, THE System SHALL capture the current GPS latitude
4. WHEN a user switches from PUBLIC to PRIVATE, THE System SHALL capture the current GPS longitude
5. THE System SHALL store the switch type (PRIVATE_TO_PUBLIC or PUBLIC_TO_PRIVATE) with the coordinates
6. THE System SHALL store the timestamp of the mode switch
7. THE System SHALL associate the switch coordinates with the visit ID

### Requirement 7: Display Mode Switch Markers on Map

**User Story:** As a field representative, I want to see markers on the map where I switched modes, so that I can visually verify my mode changes.

#### Acceptance Criteria

1. WHEN THE Visit_Map_Widget renders, THE System SHALL display a marker for each PRIVATE_TO_PUBLIC switch
2. WHEN THE Visit_Map_Widget renders, THE System SHALL display a marker for each PUBLIC_TO_PRIVATE switch
3. THE System SHALL display PRIVATE_TO_PUBLIC markers with a blue icon
4. THE System SHALL display PUBLIC_TO_PRIVATE markers with a red icon
5. THE System SHALL display switch markers with a distinct icon (different from start/end/current markers)
6. WHEN a user taps a switch marker, THE System SHALL display the switch type and timestamp
7. THE System SHALL render switch markers at the correct GPS coordinates

### Requirement 8: Enhance Switch to Public Dialog UI

**User Story:** As a field representative, I want a professional and visually appealing dialog when switching to public mode, so that the app feels polished and easy to use.

#### Acceptance Criteria

1. WHEN THE Switch_To_Public dialog opens, THE System SHALL display a gradient background using the purple theme
2. THE System SHALL use consistent spacing of 16-24 pixels between dialog elements
3. THE System SHALL display input fields with rounded corners (12px border radius)
4. THE System SHALL display icons with the purple primary color
5. THE System SHALL use elevated cards with subtle shadows for visual hierarchy
6. THE System SHALL display the dialog title with bold font weight
7. THE System SHALL use the app's primary purple color for action buttons
8. THE System SHALL display loading states with smooth animations
9. THE System SHALL align all text and inputs consistently with proper padding

### Requirement 9: Capture Odometer When Switching to Private Mode

**User Story:** As a field representative, I want to enter an odometer reading when switching from PUBLIC to PRIVATE mode, so that the system has accurate odometer data for all mode transitions.

#### Acceptance Criteria

1. WHEN a user switches from PUBLIC to PRIVATE, THE System SHALL display an odometer input dialog
2. THE System SHALL require the user to enter an odometer reading in kilometers
3. THE System SHALL validate that the odometer reading is a positive number
4. THE System SHALL validate that the odometer reading is greater than the previous odometer reading
5. IF validation fails, THEN THE System SHALL display an error message and prevent the switch
6. WHEN validation succeeds, THE System SHALL store the odometer reading with the mode switch
7. THE System SHALL associate the odometer reading with the current timestamp

### Requirement 10: Store Comprehensive Odometer History

**User Story:** As an HR manager, I want all odometer readings captured during a visit to be stored and submitted, so that I can analyze vehicle usage patterns and verify reimbursement claims.

#### Acceptance Criteria

1. WHEN a visit starts, THE System SHALL create an odometer history entry with the starting odometer reading
2. WHEN a user switches from PRIVATE to PUBLIC, THE System SHALL add an odometer history entry
3. WHEN a user switches from PUBLIC to PRIVATE, THE System SHALL add an odometer history entry
4. WHEN a visit ends, THE System SHALL add an odometer history entry with the ending odometer reading
5. THE System SHALL store the timestamp for each odometer history entry
6. THE System SHALL store the mode context (PRIVATE or PUBLIC) for each odometer history entry
7. THE System SHALL store the GPS coordinates for each odometer history entry
8. WHEN a visit is submitted, THE System SHALL include the complete odometer history in the payload
9. THE System SHALL format odometer history as a JSON array for backend submission
10. THE System SHALL ensure odometer history entries are ordered chronologically

### Requirement 11: Update VisitSegment Model for Odometer History

**User Story:** As a developer, I want the VisitSegment model to support odometer readings at mode switches, so that segment data includes complete odometer information.

#### Acceptance Criteria

1. THE VisitSegment model SHALL include an optional field for switch odometer reading
2. THE VisitSegment model SHALL include an optional field for switch GPS latitude
3. THE VisitSegment model SHALL include an optional field for switch GPS longitude
4. THE VisitSegment model SHALL include an optional field for switch timestamp
5. THE System SHALL serialize VisitSegment with all odometer fields to JSON
6. THE System SHALL deserialize VisitSegment from JSON including all odometer fields

### Requirement 12: Pass Odometer History Through Screen Flow

**User Story:** As a field representative, I want my odometer readings to be preserved as I navigate through the visit end flow, so that all data is available for final submission.

#### Acceptance Criteria

1. WHEN THE Active_Screen navigates to End_Screen, THE System SHALL pass the odometer history
2. WHEN THE End_Screen navigates to Segment_Summary_Screen, THE System SHALL pass the odometer history
3. WHEN THE Segment_Summary_Screen navigates to Verification_Screen, THE System SHALL pass the odometer history
4. WHEN THE Verification_Screen navigates to Final_Summary_Screen, THE System SHALL pass the odometer history
5. THE System SHALL preserve all odometer history entries without data loss during navigation
6. THE System SHALL validate odometer history completeness before final submission

### Requirement 13: Display Odometer History in Final Summary

**User Story:** As a field representative, I want to see all odometer readings captured during my visit on the final summary screen, so that I can verify the complete odometer trail before submission.

#### Acceptance Criteria

1. WHEN THE Final_Summary_Screen loads, THE System SHALL display a list of all odometer history entries
2. THE System SHALL display each odometer reading with its timestamp
3. THE System SHALL display each odometer reading with its mode context (PRIVATE or PUBLIC)
4. THE System SHALL format timestamps in a human-readable format (e.g., "10:30 AM")
5. THE System SHALL display odometer readings in chronological order
6. THE System SHALL use color coding (red for PRIVATE, blue for PUBLIC) for visual clarity
7. THE System SHALL display the odometer history in an expandable section to save screen space

### Requirement 14: Submit Odometer History to Backend

**User Story:** As a BI analyst, I want all odometer readings from mixed mode visits to be submitted to the backend, so that I can analyze vehicle usage patterns and detect anomalies.

#### Acceptance Criteria

1. WHEN a mixed mode visit is submitted, THE System SHALL include the odometer history in the submission payload
2. THE System SHALL format odometer history as a JSON array with the following fields: timestamp, odometer, mode, latitude, longitude
3. THE System SHALL validate that odometer history is not empty before submission
4. THE System SHALL validate that odometer history has at least 2 entries (start and end)
5. IF odometer history validation fails, THEN THE System SHALL display an error and prevent submission
6. THE System SHALL log the odometer history payload for debugging purposes
7. WHEN submission succeeds, THE System SHALL clear the odometer history from local storage

### Requirement 15: Update Routes Configuration

**User Story:** As a developer, I want all route definitions to include the new parameters (startTime, odometerHistory), so that navigation works correctly with the enhanced data flow.

#### Acceptance Criteria

1. THE /mixed-mode-end route SHALL accept startTime as a parameter
2. THE /mixed-mode-segment-summary route SHALL accept startTime and odometerHistory as parameters
3. THE /mixed-mode-verification route SHALL accept startTime and odometerHistory as parameters
4. THE /mixed-mode-final-summary route SHALL accept startTime and odometerHistory as parameters
5. THE System SHALL validate that required parameters are present when navigating to each route
6. IF required parameters are missing, THEN THE System SHALL log an error and use default values

