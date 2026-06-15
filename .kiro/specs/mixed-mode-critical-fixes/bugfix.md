# Bugfix Requirements Document: Mixed Mode Critical Fixes

## Introduction

This bugfix addresses six critical issues in the mixed mode visit tracking system that are causing incorrect distance calculations, variance reporting, segment counting, GPS marker placement, lifecycle errors, and odometer history labeling. These issues severely impact data accuracy and user experience, making the mixed mode feature unreliable for production use.

**Impact**: 
- GPS distance showing 200% of actual odometer distance (27.25 km vs 13.63 km)
- Variance calculation showing -99.91% when it should be +99.93%
- Segment counts incorrect (showing 2 public segments when user only switched once)
- GPS markers appearing at wrong locations (far from actual switch point)
- Dispose lifecycle errors causing app instability
- Odometer history showing all entries as "PRIVATE" even after switching to PUBLIC

## Bug Analysis

### 1. Current Behavior (Defect)

#### 1.1 GPS Distance Doubling
1.1.1 WHEN a mixed mode visit is completed THEN the total GPS distance shows exactly double the odometer distance (e.g., 27.25 km GPS vs 13.63 km odometer)

1.1.2 WHEN calculating total GPS distance THEN the system adds private GPS distance (13.63 km) and public GPS distance (13.62 km) to get 27.25 km, which is exactly 200% of the actual distance traveled

1.1.3 WHEN a new visit segment starts THEN the GPS tracker may not reset the checkpoint properly, causing distance accumulation from previous segments

#### 1.2 Variance Calculation Error
1.2.1 WHEN variance is calculated with GPS distance (27.25 km) greater than odometer distance (13.63 km) THEN the system displays -99.91% instead of the correct +99.93%

1.2.2 WHEN the variance formula is applied THEN it uses `((odometer - gps) / odometer) * 100` instead of the correct `((gps - odometer) / odometer) * 100`

#### 1.3 Segment Count Error
1.3.1 WHEN a user switches from PRIVATE to PUBLIC mode once and ends the visit in PUBLIC mode THEN the system shows 2 public segments instead of 1

1.3.2 WHEN ending a visit in PUBLIC mode THEN the public segment counter is incremented twice: once when switching TO public and once when ending IN public

#### 1.4 GPS Marker Location Error
1.4.1 WHEN a user clicks the mode switch button THEN the GPS location is captured AFTER the dialog is submitted, not at the moment of button click

1.4.2 WHEN the user has moved between clicking the switch button and submitting the dialog THEN the marker appears at the new location (RED arrow) instead of the actual switch location (BLUE arrow)

#### 1.5 Dispose Lifecycle Error
1.5.1 WHEN the MixedModeActiveScreen widget is disposed THEN the system attempts to use `ref.read()` after the widget is disposed, causing a "Bad state: Cannot use 'ref' after the widget was disposed" error

#### 1.6 Odometer History Mode Labels Error
1.6.1 WHEN odometer history entries are created during mode switches THEN all entries show "PRIVATE" mode label even after switching to PUBLIC mode

1.6.2 WHEN a user switches to PUBLIC mode and later ends the visit THEN the odometer history shows "PRIVATE" for all entries including the switch and end events

### 2. Expected Behavior (Correct)

#### 2.1 GPS Distance Accuracy
2.1.1 WHEN a mixed mode visit is completed THEN the total GPS distance SHALL match the odometer distance within ±10% tolerance (e.g., if odometer shows 13.63 km, GPS should show 12.27-15.00 km)

2.1.2 WHEN calculating total GPS distance THEN the system SHALL track each segment's distance only once, using checkpoint-based calculation to prevent double-counting

2.1.3 WHEN a new visit segment starts THEN the GPS tracker SHALL reset the checkpoint to the current total distance to ensure accurate segment distance calculation

#### 2.2 Variance Calculation Accuracy
2.2.1 WHEN variance is calculated with GPS distance greater than odometer distance THEN the system SHALL display a positive percentage (e.g., +99.93% for 27.25 km GPS vs 13.63 km odometer)

2.2.2 WHEN the variance formula is applied THEN it SHALL use `((gps - odometer) / odometer) * 100` to correctly show the percentage difference from the odometer reading

#### 2.3 Segment Count Accuracy
2.3.1 WHEN a user switches from PRIVATE to PUBLIC mode once and ends the visit in PUBLIC mode THEN the system SHALL show 1 public segment and 1 private segment

2.3.2 WHEN ending a visit in any mode THEN the segment counter for that mode SHALL be incremented only once, when the segment ends, not when it starts

2.3.3 WHEN switching modes THEN the system SHALL increment the segment counter for the mode being EXITED, not the mode being ENTERED

#### 2.4 GPS Marker Location Accuracy
2.4.1 WHEN a user clicks the mode switch button THEN the GPS location SHALL be captured immediately at that moment, before showing the dialog

2.4.2 WHEN the user moves after clicking the switch button THEN the marker SHALL still appear at the original switch location where the button was clicked

#### 2.5 Dispose Lifecycle Safety
2.5.1 WHEN the MixedModeActiveScreen widget is disposed THEN the system SHALL check if the widget is still mounted before using `ref.read()` to prevent lifecycle errors

2.5.2 WHEN stopping the session during dispose THEN the system SHALL handle errors gracefully without crashing the app

#### 2.6 Odometer History Mode Labels Accuracy
2.6.1 WHEN odometer history entries are created during mode switches THEN each entry SHALL show the correct mode label reflecting the current mode at that event

2.6.2 WHEN a user switches to PUBLIC mode THEN subsequent odometer history entries SHALL show "PUBLIC" mode label until switching back to PRIVATE

2.6.3 WHEN recording a mode switch event THEN the odometer history entry SHALL show the mode being EXITED (e.g., "PRIVATE" for SWITCH_TO_PUBLIC event, "PUBLIC" for SWITCH_TO_PRIVATE event)

### 3. Unchanged Behavior (Regression Prevention)

#### 3.1 GPS Tracking Continuity
3.1.1 WHEN GPS tracking is active THEN the system SHALL CONTINUE TO collect location points every 5 seconds with outlier detection

3.1.2 WHEN location points are collected THEN the system SHALL CONTINUE TO filter out GPS noise and unrealistic jumps

#### 3.2 Mode Switching Validation
3.2.1 WHEN a user attempts to switch modes THEN the system SHALL CONTINUE TO validate minimum distance of 100 meters (0.1 km) before allowing the switch

3.2.2 WHEN validation fails THEN the system SHALL CONTINUE TO show a warning message and prevent the mode switch

#### 3.3 Destination Verification
3.3.1 WHEN switching to PUBLIC mode THEN the system SHALL CONTINUE TO start destination monitoring with the selected destination

3.3.2 WHEN the destination is reached THEN the system SHALL CONTINUE TO show the "Destination REACHED" indicator

#### 3.4 Map Visualization
3.4.1 WHEN viewing the route map THEN the system SHALL CONTINUE TO display the GPS trail with mode switch markers

3.4.2 WHEN clicking the fullscreen button THEN the system SHALL CONTINUE TO show the full-screen map view

#### 3.5 Session Persistence
3.5.1 WHEN the app is backgrounded THEN the system SHALL CONTINUE TO preserve the session state for auto-resume

3.5.2 WHEN the app is reopened THEN the system SHALL CONTINUE TO restore the GPS points and session data

#### 3.6 Odometer History Recording
3.6.1 WHEN a visit starts THEN the system SHALL CONTINUE TO record the start odometer reading in the history

3.6.2 WHEN a visit ends THEN the system SHALL CONTINUE TO record the end odometer reading in the history

3.6.3 WHEN mode switches occur THEN the system SHALL CONTINUE TO record odometer readings with GPS coordinates and timestamps
