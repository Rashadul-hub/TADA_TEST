# Mixed Mode Critical Fixes - Bugfix Design

## Overview

This design addresses six critical bugs in the mixed mode visit tracking system that cause incorrect distance calculations, variance reporting, segment counting, GPS marker placement, lifecycle errors, and odometer history labeling. The root cause analysis reveals fundamental flaws in distance accumulation logic, formula errors, premature segment counting, GPS capture timing, widget lifecycle management, and mode state tracking.

**Fix Strategy**: Apply targeted corrections to distance tracking logic (use checkpoint-based calculation), fix variance formula (swap operands), adjust segment counting timing (count on exit, not entry), capture GPS coordinates before showing dialogs, add mounted checks before using `ref`, and pass current mode to odometer history entries.

## Glossary

- **Bug_Condition (C)**: The conditions that trigger each of the six bugs
- **Property (P)**: The desired correct behavior for each bug fix
- **Preservation**: Existing GPS tracking, mode switching validation, destination verification, map visualization, session persistence, and odometer history recording that must remain unchanged
- **_privateGpsDistance**: State variable tracking total GPS distance traveled in PRIVATE mode (km)
- **_publicGpsDistance**: State variable tracking total GPS distance traveled in PUBLIC mode (km)
- **_lastGpsCheckpoint**: GPS distance checkpoint at last mode switch or visit start (km)
- **_privateSegments**: Counter for completed PRIVATE segments
- **_publicSegments**: Counter for completed PUBLIC segments
- **_currentMode**: Current mode state ('private' or 'public')
- **_modeSwitchMarkers**: List of GPS markers for mode switch locations
- **_odometerHistory**: List of odometer history entries with timestamps, GPS coordinates, and mode labels

## Bug Details

### Bug 1: GPS Distance Doubling

The GPS distance shows exactly double the odometer distance (e.g., 27.25 km GPS vs 13.63 km odometer) because the system adds `_privateGpsDistance` (13.63 km) and `_publicGpsDistance` (13.62 km) to get 27.25 km, which is 200% of actual distance.

**Bug Condition:**
```
FUNCTION isBugCondition_DistanceDoubling(state)
  INPUT: state containing _privateGpsDistance, _publicGpsDistance, and route.totalKm
  OUTPUT: boolean
  
  RETURN (_privateGpsDistance + _publicGpsDistance) > (route.totalKm * 1.5)
         AND (_privateGpsDistance + _publicGpsDistance) ≈ (route.totalKm * 2.0)
END FUNCTION
```

**Examples:**
- User completes mixed mode visit with 13.63 km odometer distance → GPS shows 27.25 km (200% of actual)
- User switches PRIVATE→PUBLIC at 5 km → both `_privateGpsDistance` and `_publicGpsDistance` accumulate from 0 km, causing double-counting
- User ends visit in PUBLIC mode → total GPS distance = 13.63 + 13.62 = 27.25 km (incorrect)

### Bug 2: Variance Calculation Error

The variance calculation shows -99.91% when GPS distance (27.25 km) exceeds odometer distance (13.63 km), but it should show +99.93% to indicate GPS is 99.93% higher than odometer.

**Bug Condition:**
```
FUNCTION isBugCondition_VarianceError(gpsDistance, odometerDistance)
  INPUT: gpsDistance (double), odometerDistance (double)
  OUTPUT: boolean
  
  calculatedVariance := ((odometerDistance - gpsDistance) / odometerDistance) * 100
  expectedVariance := ((gpsDistance - odometerDistance) / odometerDistance) * 100
  
  RETURN gpsDistance > odometerDistance
         AND calculatedVariance < 0
         AND expectedVariance > 0
END FUNCTION
```

**Examples:**
- GPS = 27.25 km, Odometer = 13.63 km → Current formula: ((13.63 - 27.25) / 13.63) * 100 = -99.91% (WRONG)
- GPS = 27.25 km, Odometer = 13.63 km → Correct formula: ((27.25 - 13.63) / 13.63) * 100 = +99.93% (CORRECT)
- GPS = 12 km, Odometer = 13 km → Current formula: ((13 - 12) / 13) * 100 = +7.69% (correct for this case)

### Bug 3: Segment Count Error

The system shows 2 public segments when the user only switched to PUBLIC mode once and ended in PUBLIC mode. This happens because the segment counter increments both when switching TO public and when ending IN public.

**Bug Condition:**
```
FUNCTION isBugCondition_SegmentCount(actualSwitches, displayedSegments, endMode)
  INPUT: actualSwitches (int), displayedSegments (int), endMode (string)
  OUTPUT: boolean
  
  expectedSegments := actualSwitches + (endMode == 'public' ? 1 : 0)
  
  RETURN displayedSegments > expectedSegments
         AND displayedSegments == (actualSwitches + 2)
END FUNCTION
```

**Examples:**
- User switches PRIVATE→PUBLIC once, ends in PUBLIC → Shows 2 public segments (WRONG), should show 1
- User switches PRIVATE→PUBLIC→PRIVATE, ends in PRIVATE → Shows 2 private segments (WRONG), should show 2
- User never switches, ends in PRIVATE → Shows 1 private segment (CORRECT)

### Bug 4: GPS Marker Location Error

The GPS marker appears at the wrong location because the GPS coordinates are captured AFTER the dialog is submitted, not at the moment the switch button is clicked. If the user moves between clicking and submitting, the marker appears at the new location.

**Bug Condition:**
```
FUNCTION isBugCondition_MarkerLocation(buttonClickLocation, dialogSubmitLocation, markerLocation)
  INPUT: buttonClickLocation (LatLng), dialogSubmitLocation (LatLng), markerLocation (LatLng)
  OUTPUT: boolean
  
  distanceFromClick := calculateDistance(buttonClickLocation, markerLocation)
  distanceFromSubmit := calculateDistance(dialogSubmitLocation, markerLocation)
  
  RETURN distanceFromClick > 50 meters
         AND distanceFromSubmit < 10 meters
         AND userMovedBetweenClickAndSubmit(buttonClickLocation, dialogSubmitLocation)
END FUNCTION
```

**Examples:**
- User clicks "Switch to PUBLIC" at Location A → moves 200m → submits dialog at Location B → marker appears at Location B (WRONG), should be at Location A
- User clicks "Switch to PRIVATE" while stationary → submits dialog → marker appears at correct location (CORRECT)
- User clicks switch button in moving vehicle → stops 500m later → submits dialog → marker appears 500m away from actual switch point (WRONG)

### Bug 5: Dispose Lifecycle Error

The system throws "Bad state: Cannot use 'ref' after the widget was disposed" error when `MixedModeActiveScreen` is disposed because it calls `ref.read()` in the `dispose()` method without checking if the widget is still mounted.

**Bug Condition:**
```
FUNCTION isBugCondition_DisposeError(widgetState, refUsage)
  INPUT: widgetState (disposed/mounted), refUsage (boolean)
  OUTPUT: boolean
  
  RETURN widgetState == 'disposed'
         AND refUsage == true
         AND NOT mountedCheckPerformed
END FUNCTION
```

**Examples:**
- User navigates away from MixedModeActiveScreen → `dispose()` is called → `ref.read()` throws error (WRONG)
- User backgrounds the app → `dispose()` is called → `ref.read()` throws error (WRONG)
- User completes visit normally → `dispose()` is called with mounted check → no error (CORRECT)

### Bug 6: Odometer History Mode Labels Error

All odometer history entries show "PRIVATE" mode label even after switching to PUBLIC mode because the mode parameter is hardcoded or not updated when the current mode changes.

**Bug Condition:**
```
FUNCTION isBugCondition_OdometerHistoryMode(historyEntries, actualModeSequence)
  INPUT: historyEntries (List<OdometerHistoryEntry>), actualModeSequence (List<string>)
  OUTPUT: boolean
  
  FOR EACH entry IN historyEntries DO
    expectedMode := actualModeSequence[entry.index]
    IF entry.mode != expectedMode THEN
      RETURN true
    END IF
  END FOR
  
  RETURN false
END FUNCTION
```

**Examples:**
- User starts in PRIVATE → switches to PUBLIC → history shows ["PRIVATE", "PRIVATE"] (WRONG), should show ["PRIVATE", "PUBLIC"]
- User starts in PRIVATE → switches to PUBLIC → ends visit → history shows ["PRIVATE", "PRIVATE", "PRIVATE"] (WRONG), should show ["PRIVATE", "PUBLIC", "PRIVATE"]
- User never switches modes → history shows ["PRIVATE", "PRIVATE"] (CORRECT)

## Expected Behavior

### Preservation Requirements

**Unchanged Behaviors:**
- GPS tracking must continue to collect location points every 5 seconds with outlier detection
- Mode switching validation must continue to require minimum 100 meters (0.1 km) before allowing switch
- Destination verification must continue to start monitoring when switching to PUBLIC mode
- Map visualization must continue to display GPS trail with mode switch markers
- Session persistence must continue to preserve state for auto-resume when app is backgrounded
- Odometer history recording must continue to capture timestamps and GPS coordinates for all events

**Scope:**
All inputs and behaviors that do NOT involve distance calculation, variance formula, segment counting, GPS marker timing, widget disposal, or mode label assignment should be completely unaffected by these fixes. This includes:
- GPS point collection and filtering
- Mode switch validation logic
- Destination monitoring
- Map rendering
- Session state management
- Odometer history timestamp and coordinate capture

## Hypothesized Root Cause

Based on the bug analysis, the root causes are:

1. **Distance Accumulation Logic Error**: The code accumulates GPS distance separately for `_privateGpsDistance` and `_publicGpsDistance` but doesn't use a checkpoint-based approach. Each segment calculates distance from 0 instead of from the last checkpoint, causing double-counting.

2. **Variance Formula Operand Swap**: The variance formula uses `((odometer - gps) / odometer) * 100` instead of `((gps - odometer) / odometer) * 100`, causing negative percentages when GPS exceeds odometer.

3. **Premature Segment Counting**: The segment counter increments when switching TO a mode instead of when EXITING a mode, causing the final segment to be counted twice (once on switch, once on end).

4. **GPS Capture Timing**: The GPS coordinates are captured inside the dialog submission handler (after user input) instead of immediately when the switch button is clicked, causing location drift.

5. **Missing Mounted Check**: The `dispose()` method calls `ref.read()` without checking `if (mounted)` first, causing lifecycle errors when the widget is disposed.

6. **Hardcoded Mode Labels**: The `_addOdometerHistoryEntry()` function receives a hardcoded mode parameter instead of using `_currentMode` state variable, causing incorrect mode labels after switches.

## Correctness Properties

Property 1: Bug Condition - GPS Distance Accuracy

_For any_ mixed mode visit where multiple segments are tracked, the fixed distance calculation SHALL use checkpoint-based logic to ensure each segment's distance is counted only once, resulting in total GPS distance that matches odometer distance within ±10% tolerance.

**Validates: Requirements 2.1.1, 2.1.2, 2.1.3**

Property 2: Bug Condition - Variance Calculation Accuracy

_For any_ variance calculation where GPS distance differs from odometer distance, the fixed formula SHALL use `((gps - odometer) / odometer) * 100` to correctly show positive percentages when GPS exceeds odometer and negative percentages when GPS is less than odometer.

**Validates: Requirements 2.2.1, 2.2.2**

Property 3: Bug Condition - Segment Count Accuracy

_For any_ mixed mode visit with mode switches, the fixed segment counting logic SHALL increment the counter for the mode being EXITED (not entered), ensuring each segment is counted exactly once when it ends.

**Validates: Requirements 2.3.1, 2.3.2, 2.3.3**

Property 4: Bug Condition - GPS Marker Location Accuracy

_For any_ mode switch event, the fixed GPS capture logic SHALL capture coordinates immediately when the switch button is clicked (before showing the dialog), ensuring markers appear at the actual switch location regardless of user movement.

**Validates: Requirements 2.4.1, 2.4.2**

Property 5: Bug Condition - Dispose Lifecycle Safety

_For any_ widget disposal event, the fixed dispose method SHALL check `if (mounted)` before using `ref.read()` and handle errors gracefully to prevent lifecycle crashes.

**Validates: Requirements 2.5.1, 2.5.2**

Property 6: Bug Condition - Odometer History Mode Labels Accuracy

_For any_ odometer history entry creation, the fixed logic SHALL use the current mode state (`_currentMode`) to ensure each entry shows the correct mode label reflecting the mode at that event.

**Validates: Requirements 2.6.1, 2.6.2, 2.6.3**

Property 7: Preservation - GPS Tracking Continuity

_For any_ GPS tracking session, the fixed code SHALL produce exactly the same location point collection and filtering behavior as the original code, preserving outlier detection and 5-second intervals.

**Validates: Requirements 3.1.1, 3.1.2**

Property 8: Preservation - Mode Switching Validation

_For any_ mode switch attempt, the fixed code SHALL produce exactly the same validation behavior as the original code, preserving the 100-meter minimum distance requirement.

**Validates: Requirements 3.2.1, 3.2.2**

Property 9: Preservation - Destination Verification

_For any_ PUBLIC mode segment, the fixed code SHALL produce exactly the same destination monitoring behavior as the original code, preserving the "Destination REACHED" indicator.

**Validates: Requirements 3.3.1, 3.3.2**

Property 10: Preservation - Map Visualization

_For any_ map rendering, the fixed code SHALL produce exactly the same visual display as the original code, preserving GPS trail and mode switch markers.

**Validates: Requirements 3.4.1, 3.4.2**

Property 11: Preservation - Session Persistence

_For any_ app backgrounding or reopening, the fixed code SHALL produce exactly the same session restoration behavior as the original code, preserving GPS points and session data.

**Validates: Requirements 3.5.1, 3.5.2**

Property 12: Preservation - Odometer History Recording

_For any_ odometer history event, the fixed code SHALL produce exactly the same timestamp and GPS coordinate capture behavior as the original code, preserving the recording mechanism.

**Validates: Requirements 3.6.1, 3.6.2, 3.6.3**

## Fix Implementation

### Changes Required

Assuming our root cause analysis is correct:

**File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

**Function**: `_MixedModeActiveScreenState` class

**Specific Changes**:

1. **Fix GPS Distance Doubling (Bug 1)**:
   - **Location**: `_proceedWithEndVisit()` method, line ~1250
   - **Change**: Remove the addition of `_privateGpsDistance + _publicGpsDistance`
   - **Implementation**: Use `route.totalKm` directly as the total GPS distance instead of summing the separate mode distances
   - **Rationale**: The checkpoint-based logic already tracks distance correctly in `route.totalKm`, so we don't need to sum separate mode distances

2. **Fix Variance Calculation Error (Bug 2)**:
   - **Location**: `lib/screens/mixed_visits/mixed_mode_verification_screen.dart`, line ~50
   - **Change**: Swap operands in variance formula
   - **Implementation**: Change `((odometerDistance - widget.totalDistance) / odometerDistance) * 100` to `((widget.totalDistance - odometerDistance) / odometerDistance) * 100`
   - **Rationale**: Variance should show percentage difference FROM odometer reading, so GPS - odometer gives correct sign

3. **Fix Segment Count Error (Bug 3)**:
   - **Location**: `_showPublicModeSetupDialog()` method, line ~850
   - **Change**: Remove segment increment when switching TO public mode
   - **Implementation**: Delete the line `_publicSegments++;` from the mode switch handler
   - **Additional Change**: In `_proceedWithEndVisit()`, keep the segment increment for the ending mode (this is correct)
   - **Rationale**: Segments should be counted when they END, not when they START

4. **Fix GPS Marker Location Error (Bug 4)**:
   - **Location**: `_switchToPublicMode()` method, line ~200
   - **Change**: Capture GPS coordinates BEFORE showing the dialog
   - **Implementation**: Move `LocationService.getCurrentLocation()` call from inside dialog submission handler to before `showDialog()` call
   - **Additional Change**: Pass captured coordinates as parameters to the dialog
   - **Rationale**: GPS location at button click time is the true switch location, not location at dialog submission time

5. **Fix Dispose Lifecycle Error (Bug 5)**:
   - **Location**: `dispose()` method, line ~180
   - **Change**: Add mounted check before using `ref.read()`
   - **Implementation**: Wrap `ref.read(visitRouteTrackerProvider.notifier).stopSession()` in `if (mounted) { try { ... } catch (e) { ... } }`
   - **Rationale**: Widget may be disposed before `ref` is accessed, causing lifecycle errors

6. **Fix Odometer History Mode Labels Error (Bug 6)**:
   - **Location**: `_addOdometerHistoryEntry()` calls throughout the file
   - **Change**: Use `_currentMode` state variable instead of hardcoded mode parameter
   - **Implementation**: For SWITCH_TO_PUBLIC event, use the mode being EXITED (PRIVATE). For SWITCH_TO_PRIVATE event, use the mode being EXITED (PUBLIC). For END event, use `_currentMode`.
   - **Rationale**: Mode labels should reflect the mode at the time of the event, not a hardcoded value

## Testing Strategy

### Validation Approach

The testing strategy follows a two-phase approach: first, surface counterexamples that demonstrate each bug on unfixed code, then verify each fix works correctly and preserves existing behavior.

### Exploratory Bug Condition Checking

**Goal**: Surface counterexamples that demonstrate all six bugs BEFORE implementing the fixes. Confirm or refute the root cause analysis. If we refute, we will need to re-hypothesize.

**Test Plan**: Write tests that simulate mixed mode visits with mode switches, distance calculations, variance calculations, segment counting, GPS marker placement, widget disposal, and odometer history recording. Run these tests on the UNFIXED code to observe failures and understand the root causes.

**Test Cases**:
1. **Distance Doubling Test**: Start mixed mode visit → switch PRIVATE→PUBLIC at 5 km → end at 10 km → assert total GPS distance ≈ 10 km (will fail on unfixed code, showing ~20 km)
2. **Variance Calculation Test**: Complete visit with GPS = 27.25 km, Odometer = 13.63 km → assert variance = +99.93% (will fail on unfixed code, showing -99.91%)
3. **Segment Count Test**: Start in PRIVATE → switch to PUBLIC once → end in PUBLIC → assert publicSegments = 1 (will fail on unfixed code, showing 2)
4. **GPS Marker Location Test**: Click switch button at Location A → move 200m → submit dialog at Location B → assert marker is at Location A (will fail on unfixed code, marker at Location B)
5. **Dispose Lifecycle Test**: Navigate away from MixedModeActiveScreen → assert no lifecycle errors (will fail on unfixed code with "Cannot use 'ref' after disposed" error)
6. **Odometer History Mode Test**: Start in PRIVATE → switch to PUBLIC → assert second history entry shows "PUBLIC" mode (will fail on unfixed code, showing "PRIVATE")

**Expected Counterexamples**:
- GPS distance showing exactly 200% of actual distance (double-counting)
- Variance showing negative percentage when GPS > odometer
- Segment count showing N+1 instead of N segments
- GPS markers appearing at dialog submission location instead of button click location
- Lifecycle errors when widget is disposed
- Odometer history showing all "PRIVATE" labels even after switching to PUBLIC

### Fix Checking

**Goal**: Verify that for all inputs where each bug condition holds, the fixed functions produce the expected behavior.

**Pseudocode:**
```
FOR ALL visit WHERE isBugCondition_DistanceDoubling(visit) DO
  result := calculateTotalDistance_fixed(visit)
  ASSERT result ≈ visit.odometerDistance (within ±10%)
END FOR

FOR ALL calculation WHERE isBugCondition_VarianceError(calculation) DO
  result := calculateVariance_fixed(calculation.gps, calculation.odometer)
  ASSERT result > 0 WHEN calculation.gps > calculation.odometer
  ASSERT result < 0 WHEN calculation.gps < calculation.odometer
END FOR

FOR ALL visit WHERE isBugCondition_SegmentCount(visit) DO
  result := countSegments_fixed(visit)
  ASSERT result == visit.actualSwitches + (visit.endMode == 'public' ? 1 : 0)
END FOR

FOR ALL switch WHERE isBugCondition_MarkerLocation(switch) DO
  result := captureGPSLocation_fixed(switch)
  ASSERT distance(result, switch.buttonClickLocation) < 10 meters
END FOR

FOR ALL disposal WHERE isBugCondition_DisposeError(disposal) DO
  result := dispose_fixed(disposal)
  ASSERT NO lifecycle errors thrown
END FOR

FOR ALL entry WHERE isBugCondition_OdometerHistoryMode(entry) DO
  result := createHistoryEntry_fixed(entry)
  ASSERT result.mode == entry.actualMode
END FOR
```

### Preservation Checking

**Goal**: Verify that for all inputs where the bug conditions do NOT hold, the fixed functions produce the same result as the original functions.

**Pseudocode:**
```
FOR ALL tracking WHERE NOT isBugCondition_DistanceDoubling(tracking) DO
  ASSERT gpsTracking_original(tracking) = gpsTracking_fixed(tracking)
END FOR

FOR ALL validation WHERE NOT isBugCondition_VarianceError(validation) DO
  ASSERT modeValidation_original(validation) = modeValidation_fixed(validation)
END FOR

FOR ALL monitoring WHERE NOT isBugCondition_SegmentCount(monitoring) DO
  ASSERT destinationMonitoring_original(monitoring) = destinationMonitoring_fixed(monitoring)
END FOR

FOR ALL rendering WHERE NOT isBugCondition_MarkerLocation(rendering) DO
  ASSERT mapRendering_original(rendering) = mapRendering_fixed(rendering)
END FOR

FOR ALL persistence WHERE NOT isBugCondition_DisposeError(persistence) DO
  ASSERT sessionPersistence_original(persistence) = sessionPersistence_fixed(persistence)
END FOR

FOR ALL recording WHERE NOT isBugCondition_OdometerHistoryMode(recording) DO
  ASSERT odometerRecording_original(recording) = odometerRecording_fixed(recording)
END FOR
```

**Testing Approach**: Property-based testing is recommended for preservation checking because:
- It generates many test cases automatically across the input domain
- It catches edge cases that manual unit tests might miss
- It provides strong guarantees that behavior is unchanged for all non-buggy inputs

**Test Plan**: Observe behavior on UNFIXED code first for GPS tracking, mode validation, destination monitoring, map rendering, session persistence, and odometer recording, then write property-based tests capturing that behavior.

**Test Cases**:
1. **GPS Tracking Preservation**: Observe that location points are collected every 5 seconds with outlier detection on unfixed code, then write test to verify this continues after fix
2. **Mode Validation Preservation**: Observe that 100-meter minimum distance is enforced on unfixed code, then write test to verify this continues after fix
3. **Destination Monitoring Preservation**: Observe that "Destination REACHED" indicator appears correctly on unfixed code, then write test to verify this continues after fix
4. **Map Rendering Preservation**: Observe that GPS trail and markers display correctly on unfixed code, then write test to verify this continues after fix
5. **Session Persistence Preservation**: Observe that app backgrounding preserves session state on unfixed code, then write test to verify this continues after fix
6. **Odometer Recording Preservation**: Observe that timestamps and GPS coordinates are captured correctly on unfixed code, then write test to verify this continues after fix

### Unit Tests

- Test distance calculation with checkpoint-based logic for various segment sequences
- Test variance formula with GPS > odometer, GPS < odometer, and GPS ≈ odometer cases
- Test segment counting for different mode switch patterns (0 switches, 1 switch, multiple switches)
- Test GPS capture timing with simulated user movement between button click and dialog submission
- Test dispose method with mounted and unmounted widget states
- Test odometer history mode labels for all event types (START, SWITCH_TO_PUBLIC, SWITCH_TO_PRIVATE, END)

### Property-Based Tests

- Generate random mixed mode visits with varying segment counts and verify distance accuracy
- Generate random GPS/odometer pairs and verify variance formula correctness
- Generate random mode switch sequences and verify segment count accuracy
- Generate random GPS locations and verify marker placement accuracy
- Generate random widget lifecycle events and verify no disposal errors
- Generate random mode sequences and verify odometer history mode labels

### Integration Tests

- Test full mixed mode visit flow with multiple switches and verify all six fixes work together
- Test variance verification screen with various GPS/odometer combinations
- Test map visualization with mode switch markers at correct locations
- Test app backgrounding and reopening with session restoration
- Test odometer history display with correct mode labels throughout visit