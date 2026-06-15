# Implementation Plan

## Overview
This task list implements fixes for 6 critical bugs in the mixed mode visit tracking system:
1. GPS distance doubling (showing 200% of actual distance)
2. Variance calculation error (showing -99.91% instead of +99.93%)
3. Segment count error (showing 2 segments when only 1 switch occurred)
4. GPS marker location error (markers appearing at wrong locations)
5. Dispose lifecycle error ("Cannot use 'ref' after disposed")
6. Odometer history mode labels error (all entries showing "PRIVATE")

## Task List

- [x] 1. Write bug condition exploration tests (BEFORE implementing fixes)
  - **Property 1: Bug Condition** - All Six Critical Bugs
  - **CRITICAL**: These tests MUST FAIL on unfixed code - failures confirm the bugs exist
  - **DO NOT attempt to fix the tests or the code when they fail**
  - **NOTE**: These tests encode the expected behavior - they will validate the fixes when they pass after implementation
  - **GOAL**: Surface counterexamples that demonstrate all six bugs exist
  - **Scoped PBT Approach**: For deterministic bugs, scope properties to concrete failing cases to ensure reproducibility
  - Test implementation details from Bug Condition specifications in design
  - The test assertions should match the Expected Behavior Properties from design
  - Run tests on UNFIXED code
  - **EXPECTED OUTCOME**: Tests FAIL (this is correct - it proves the bugs exist)
  - Document counterexamples found to understand root causes
  - Mark task complete when tests are written, run, and failures are documented
  - _Requirements: 1.1.1, 1.1.2, 1.1.3, 1.2.1, 1.2.2, 1.3.1, 1.3.2, 1.4.1, 1.4.2, 1.5.1, 1.6.1, 1.6.2_

  - [x] 1.1 Test Bug 1: GPS Distance Doubling
    - Create widget test for mixed mode visit with mode switch
    - Start visit in PRIVATE mode → switch to PUBLIC at 5 km → end at 10 km
    - Assert total GPS distance ≈ 10 km (within ±10% tolerance)
    - **EXPECTED**: Test FAILS on unfixed code, showing ~20 km (200% of actual)
    - Document counterexample: GPS distance = 2 × odometer distance
    - Verify bug condition: `(_privateGpsDistance + _publicGpsDistance) > (route.totalKm * 1.5)`
    - _Bug_Condition: isBugCondition_DistanceDoubling from design_

  - [x] 1.2 Test Bug 2: Variance Calculation Error
    - Create unit test for variance calculation
    - Test case: GPS = 27.25 km, Odometer = 13.63 km
    - Assert variance = +99.93% (positive percentage)
    - **EXPECTED**: Test FAILS on unfixed code, showing -99.91% (negative)
    - Document counterexample: variance sign is inverted when GPS > odometer
    - Verify bug condition: `gpsDistance > odometerDistance AND calculatedVariance < 0`
    - _Bug_Condition: isBugCondition_VarianceError from design_

  - [x] 1.3 Test Bug 3: Segment Count Error
    - Create widget test for mode switching
    - Start in PRIVATE → switch to PUBLIC once → end in PUBLIC
    - Assert publicSegments = 1, privateSegments = 1
    - **EXPECTED**: Test FAILS on unfixed code, showing publicSegments = 2
    - Document counterexample: segment counter increments twice (on switch and on end)
    - Verify bug condition: `displayedSegments > expectedSegments`
    - _Bug_Condition: isBugCondition_SegmentCount from design_

  - [x] 1.4 Test Bug 4: GPS Marker Location Error
    - Create widget test for GPS marker placement
    - Simulate: click switch button at Location A → move 200m → submit dialog at Location B
    - Assert marker latitude/longitude matches Location A (button click location)
    - **EXPECTED**: Test FAILS on unfixed code, marker appears at Location B (dialog submission location)
    - Document counterexample: marker location = dialog submission location, not button click location
    - Verify bug condition: `distanceFromClick > 50 meters AND distanceFromSubmit < 10 meters`
    - _Bug_Condition: isBugCondition_MarkerLocation from design_

  - [x] 1.5 Test Bug 5: Dispose Lifecycle Error
    - Create widget test for disposal
    - Navigate to MixedModeActiveScreen → navigate away (trigger dispose)
    - Assert no "Cannot use 'ref' after disposed" error is thrown
    - **EXPECTED**: Test FAILS on unfixed code, throwing lifecycle error
    - Document counterexample: `ref.read()` called in `dispose()` without mounted check
    - Verify bug condition: `widgetState == 'disposed' AND refUsage == true`
    - _Bug_Condition: isBugCondition_DisposeError from design_

  - [x] 1.6 Test Bug 6: Odometer History Mode Labels Error
    - Create widget test for odometer history
    - Start in PRIVATE → switch to PUBLIC → end visit
    - Assert odometer history entries show correct mode labels: ["PRIVATE", "PUBLIC", "PRIVATE"]
    - **EXPECTED**: Test FAILS on unfixed code, showing all "PRIVATE" labels
    - Document counterexample: all history entries show "PRIVATE" even after switching to PUBLIC
    - Verify bug condition: `entry.mode != expectedMode` for entries after mode switch
    - _Bug_Condition: isBugCondition_OdometerHistoryMode from design_

- [x] 2. Write preservation property tests (BEFORE implementing fixes)
  - **Property 2: Preservation** - Non-Buggy Behavior Preservation
  - **IMPORTANT**: Follow observation-first methodology
  - Observe behavior on UNFIXED code for non-buggy inputs
  - Write property-based tests capturing observed behavior patterns from Preservation Requirements
  - Property-based testing generates many test cases for stronger guarantees
  - Run tests on UNFIXED code
  - **EXPECTED OUTCOME**: Tests PASS (this confirms baseline behavior to preserve)
  - Mark task complete when tests are written, run, and passing on unfixed code
  - _Requirements: 3.1.1, 3.1.2, 3.2.1, 3.2.2, 3.3.1, 3.3.2, 3.4.1, 3.4.2, 3.5.1, 3.5.2, 3.6.1, 3.6.2, 3.6.3_

  - [x] 2.1 Test Preservation: GPS Tracking Continuity
    - Observe: Location points collected every 5 seconds with outlier detection on unfixed code
    - Write property-based test: for all tracking sessions, location points are collected at 5-second intervals
    - Verify test PASSES on UNFIXED code
    - This ensures GPS tracking behavior is unchanged after fixes
    - _Preservation: GPS tracking must continue to collect location points every 5 seconds with outlier detection_

  - [x] 2.2 Test Preservation: Mode Switching Validation
    - Observe: 100-meter minimum distance enforced before allowing mode switch on unfixed code
    - Write property-based test: for all mode switch attempts with distance < 0.1 km, switch is blocked
    - Verify test PASSES on UNFIXED code
    - This ensures mode validation behavior is unchanged after fixes
    - _Preservation: Mode switching validation must continue to require minimum 100 meters_

  - [x] 2.3 Test Preservation: Destination Verification
    - Observe: "Destination REACHED" indicator appears when within 100m of destination on unfixed code
    - Write property-based test: for all PUBLIC mode segments, destination monitoring is active
    - Verify test PASSES on UNFIXED code
    - This ensures destination monitoring behavior is unchanged after fixes
    - _Preservation: Destination verification must continue to start monitoring when switching to PUBLIC mode_

  - [x] 2.4 Test Preservation: Map Visualization
    - Observe: GPS trail and mode switch markers display correctly on unfixed code
    - Write property-based test: for all route maps, GPS points and markers are rendered
    - Verify test PASSES on UNFIXED code
    - This ensures map rendering behavior is unchanged after fixes
    - _Preservation: Map visualization must continue to display GPS trail with mode switch markers_

  - [x] 2.5 Test Preservation: Session Persistence
    - Observe: App backgrounding preserves session state on unfixed code
    - Write property-based test: for all backgrounding events, session state is restored on reopen
    - Verify test PASSES on UNFIXED code
    - This ensures session persistence behavior is unchanged after fixes
    - _Preservation: Session persistence must continue to preserve state for auto-resume_

  - [x] 2.6 Test Preservation: Odometer History Recording
    - Observe: Timestamps and GPS coordinates captured correctly on unfixed code
    - Write property-based test: for all odometer events, timestamp and GPS coordinates are recorded
    - Verify test PASSES on UNFIXED code
    - This ensures odometer recording mechanism is unchanged after fixes
    - _Preservation: Odometer history recording must continue to capture timestamps and GPS coordinates_

- [x] 3. Implement all six critical fixes

  - [x] 3.1 Fix Bug 1: GPS Distance Doubling
    - **File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
    - **Location**: `_proceedWithEndVisit()` method, line ~1250
    - **Change**: Use `route.totalKm` directly instead of summing `_privateGpsDistance + _publicGpsDistance`
    - **Implementation**: Replace `final totalGpsDistance = _privateGpsDistance + _publicGpsDistance;` with `final totalGpsDistance = route.totalKm;`
    - **Rationale**: The checkpoint-based logic in `route.totalKm` already tracks distance correctly, so we don't need to sum separate mode distances
    - **Note**: Keep the separate `_privateGpsDistance` and `_publicGpsDistance` tracking for segment-level reporting, but use `route.totalKm` for total distance
    - _Bug_Condition: isBugCondition_DistanceDoubling(state) where (_privateGpsDistance + _publicGpsDistance) > (route.totalKm * 1.5)_
    - _Expected_Behavior: Total GPS distance SHALL match odometer distance within ±10% tolerance_
    - _Preservation: GPS tracking continuity, mode switching validation, destination verification, map visualization, session persistence, odometer history recording_
    - _Requirements: 1.1.1, 1.1.2, 1.1.3, 2.1.1, 2.1.2, 2.1.3_

  - [x] 3.2 Fix Bug 2: Variance Calculation Error
    - **File**: `lib/screens/mixed_visits/mixed_mode_verification_screen.dart`
    - **Location**: `_performVerification()` method, line ~50
    - **Change**: Swap operands in variance formula
    - **Implementation**: Change `final variance = ((odometerDistance - widget.totalDistance) / odometerDistance) * 100;` to `final variance = ((widget.totalDistance - odometerDistance) / odometerDistance) * 100;`
    - **Rationale**: Variance should show percentage difference FROM odometer reading, so GPS - odometer gives correct sign (positive when GPS > odometer, negative when GPS < odometer)
    - _Bug_Condition: isBugCondition_VarianceError(gpsDistance, odometerDistance) where gpsDistance > odometerDistance AND calculatedVariance < 0_
    - _Expected_Behavior: Variance SHALL use ((gps - odometer) / odometer) * 100 to correctly show positive percentages when GPS > odometer_
    - _Preservation: GPS tracking continuity, mode switching validation, destination verification, map visualization, session persistence, odometer history recording_
    - _Requirements: 1.2.1, 1.2.2, 2.2.1, 2.2.2_

  - [x] 3.3 Fix Bug 3: Segment Count Error
    - **File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
    - **Location**: `_showPublicModeSetupDialog()` method, line ~850 (inside dialog submission handler)
    - **Change**: Remove segment increment when switching TO public mode
    - **Implementation**: Delete or comment out any line that increments `_publicSegments` inside the PRIVATE→PUBLIC switch handler
    - **Rationale**: Segments should be counted when they END, not when they START. The segment counter is correctly incremented in `_proceedWithEndVisit()` when ending in that mode, and in `_captureGPSAndSwitchToPrivate()` when exiting PUBLIC mode.
    - **Additional Note**: Verify that `_captureGPSAndSwitchToPrivate()` correctly increments `_publicSegments++` when switching FROM public TO private (this is correct - counting the segment that just ended)
    - _Bug_Condition: isBugCondition_SegmentCount(actualSwitches, displayedSegments, endMode) where displayedSegments > expectedSegments_
    - _Expected_Behavior: Segment counter SHALL be incremented only once when the segment ends, not when it starts_
    - _Preservation: GPS tracking continuity, mode switching validation, destination verification, map visualization, session persistence, odometer history recording_
    - _Requirements: 1.3.1, 1.3.2, 2.3.1, 2.3.2, 2.3.3_

  - [x] 3.4 Fix Bug 4: GPS Marker Location Error
    - **File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
    - **Location**: `_switchToPublicMode()` method, line ~200
    - **Change**: Capture GPS coordinates BEFORE showing the dialog
    - **Implementation**: 
      1. Move `final currentLocation = await LocationService.getCurrentLocation();` from inside the dialog submission handler to BEFORE the `showDialog()` call
      2. Store the captured location in variables: `final switchLocation = currentLocation;`
      3. Pass `switchLocation` to the dialog submission handler
      4. Use `switchLocation.latitude` and `switchLocation.longitude` when creating the mode switch marker
    - **Rationale**: GPS location at button click time is the true switch location, not location at dialog submission time
    - **Note**: Apply the same fix to `_switchToPrivateMode()` method for consistency
    - _Bug_Condition: isBugCondition_MarkerLocation(buttonClickLocation, dialogSubmitLocation, markerLocation) where distanceFromClick > 50 meters_
    - _Expected_Behavior: GPS location SHALL be captured immediately when switch button is clicked, before showing the dialog_
    - _Preservation: GPS tracking continuity, mode switching validation, destination verification, map visualization, session persistence, odometer history recording_
    - _Requirements: 1.4.1, 1.4.2, 2.4.1, 2.4.2_

  - [x] 3.5 Fix Bug 5: Dispose Lifecycle Error
    - **File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
    - **Location**: `dispose()` method, line ~180
    - **Change**: Add mounted check before using `ref.read()`
    - **Implementation**: 
      ```dart
      @override
      void dispose() {
        _stopwatch.stop();
        _timerUpdateTimer?.cancel();
        // FIX: Check if mounted before using ref to avoid lifecycle errors
        if (mounted) {
          try {
            ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: false);
          } catch (e) {
            print('⚠️  [MixedModeActiveScreen] Error stopping session in dispose: $e');
          }
        }
        super.dispose();
      }
      ```
    - **Rationale**: Widget may be disposed before `ref` is accessed, causing lifecycle errors. The mounted check prevents this.
    - **Note**: The code already has this fix in place (line 180-190), so verify it's working correctly
    - _Bug_Condition: isBugCondition_DisposeError(widgetState, refUsage) where widgetState == 'disposed' AND refUsage == true_
    - _Expected_Behavior: System SHALL check if widget is mounted before using ref.read() to prevent lifecycle errors_
    - _Preservation: GPS tracking continuity, mode switching validation, destination verification, map visualization, session persistence, odometer history recording_
    - _Requirements: 1.5.1, 2.5.1, 2.5.2_

  - [x] 3.6 Fix Bug 6: Odometer History Mode Labels Error
    - **File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
    - **Location**: All `_addOdometerHistoryEntry()` calls throughout the file
    - **Change**: Use `_currentMode` state variable instead of hardcoded mode parameter
    - **Implementation**:
      1. For START event (line ~170): Use `mode: 'PRIVATE'` (correct - mixed mode always starts in PRIVATE)
      2. For SWITCH_TO_PUBLIC event (line ~890): Use `mode: 'PRIVATE'` (correct - this is the mode being EXITED)
      3. For SWITCH_TO_PRIVATE event (line ~1150): Use `mode: 'PUBLIC'` (correct - this is the mode being EXITED)
      4. For END event: Add `_addOdometerHistoryEntry()` call in `_proceedWithEndVisit()` using `mode: _currentMode` (the mode at visit end)
    - **Rationale**: Mode labels should reflect the mode at the time of the event. For switch events, use the mode being EXITED. For end event, use the current mode.
    - **Note**: The current implementation already uses correct mode labels for switch events. Verify that END event is also recorded with correct mode.
    - _Bug_Condition: isBugCondition_OdometerHistoryMode(historyEntries, actualModeSequence) where entry.mode != expectedMode_
    - _Expected_Behavior: Each odometer history entry SHALL show the correct mode label reflecting the mode at that event_
    - _Preservation: GPS tracking continuity, mode switching validation, destination verification, map visualization, session persistence, odometer history recording_
    - _Requirements: 1.6.1, 1.6.2, 2.6.1, 2.6.2, 2.6.3_

  - [ ]* 3.7 Verify bug condition exploration tests now pass
    - **Property 1: Expected Behavior** - All Six Critical Bugs Fixed
    - **IMPORTANT**: Re-run the SAME tests from task 1 - do NOT write new tests
    - The tests from task 1 encode the expected behavior
    - When these tests pass, it confirms the expected behavior is satisfied
    - Run all bug condition exploration tests from step 1
    - **EXPECTED OUTCOME**: All tests PASS (confirms all bugs are fixed)
    - _Requirements: Expected Behavior Properties from design (Properties 1-6)_

    - [ ]* 3.7.1 Verify Bug 1 Fix: GPS Distance Accuracy
      - Re-run test from task 1.1
      - Assert total GPS distance ≈ 10 km (within ±10% tolerance)
      - **EXPECTED**: Test PASSES (confirms GPS distance doubling is fixed)
      - _Expected_Behavior: Total GPS distance matches odometer distance within ±10% tolerance_

    - [ ]* 3.7.2 Verify Bug 2 Fix: Variance Calculation Accuracy
      - Re-run test from task 1.2
      - Assert variance = +99.93% (positive percentage)
      - **EXPECTED**: Test PASSES (confirms variance calculation is fixed)
      - _Expected_Behavior: Variance shows positive percentage when GPS > odometer_

    - [ ]* 3.7.3 Verify Bug 3 Fix: Segment Count Accuracy
      - Re-run test from task 1.3
      - Assert publicSegments = 1, privateSegments = 1
      - **EXPECTED**: Test PASSES (confirms segment counting is fixed)
      - _Expected_Behavior: Each segment is counted exactly once when it ends_

    - [ ]* 3.7.4 Verify Bug 4 Fix: GPS Marker Location Accuracy
      - Re-run test from task 1.4
      - Assert marker location matches button click location (Location A)
      - **EXPECTED**: Test PASSES (confirms GPS marker placement is fixed)
      - _Expected_Behavior: GPS marker appears at button click location, not dialog submission location_

    - [ ]* 3.7.5 Verify Bug 5 Fix: Dispose Lifecycle Safety
      - Re-run test from task 1.5
      - Assert no lifecycle errors thrown
      - **EXPECTED**: Test PASSES (confirms dispose lifecycle is fixed)
      - _Expected_Behavior: No "Cannot use 'ref' after disposed" errors occur_

    - [ ]* 3.7.6 Verify Bug 6 Fix: Odometer History Mode Labels Accuracy
      - Re-run test from task 1.6
      - Assert odometer history shows correct mode labels: ["PRIVATE", "PUBLIC", "PRIVATE"]
      - **EXPECTED**: Test PASSES (confirms odometer history mode labels are fixed)
      - _Expected_Behavior: Each odometer history entry shows correct mode label_

  - [ ]* 3.8 Verify preservation tests still pass
    - **Property 2: Preservation** - Non-Buggy Behavior Unchanged
    - **IMPORTANT**: Re-run the SAME tests from task 2 - do NOT write new tests
    - Run all preservation property tests from step 2
    - **EXPECTED OUTCOME**: All tests PASS (confirms no regressions)
    - Confirm all preservation tests still pass after fixes (no regressions)
    - _Requirements: Preservation Requirements from design (Properties 7-12)_

    - [ ]* 3.8.1 Verify GPS Tracking Continuity Preserved
      - Re-run test from task 2.1
      - **EXPECTED**: Test PASSES (confirms GPS tracking unchanged)

    - [ ]* 3.8.2 Verify Mode Switching Validation Preserved
      - Re-run test from task 2.2
      - **EXPECTED**: Test PASSES (confirms mode validation unchanged)

    - [ ]* 3.8.3 Verify Destination Verification Preserved
      - Re-run test from task 2.3
      - **EXPECTED**: Test PASSES (confirms destination monitoring unchanged)

    - [ ]* 3.8.4 Verify Map Visualization Preserved
      - Re-run test from task 2.4
      - **EXPECTED**: Test PASSES (confirms map rendering unchanged)

    - [ ]* 3.8.5 Verify Session Persistence Preserved
      - Re-run test from task 2.5
      - **EXPECTED**: Test PASSES (confirms session persistence unchanged)

    - [ ]* 3.8.6 Verify Odometer History Recording Preserved
      - Re-run test from task 2.6
      - **EXPECTED**: Test PASSES (confirms odometer recording unchanged)

- [x] 4. Checkpoint - Ensure all tests pass
  - Ensure all bug condition exploration tests pass (task 3.7)
  - Ensure all preservation tests pass (task 3.8)
  - Run full test suite to verify no regressions
  - If any tests fail, investigate and fix before proceeding
  - Ask the user if questions arise

## Notes

- **Test-First Approach**: Tasks 1 and 2 MUST be completed BEFORE implementing fixes (task 3)
- **Observation-First for Preservation**: Task 2 requires observing behavior on UNFIXED code first
- **Property-Based Testing**: Recommended for preservation tests (task 2) for stronger guarantees
- **Scoped PBT for Deterministic Bugs**: For bugs with concrete failing cases, scope properties to those cases
- **No New Tests in Verification**: Tasks 3.7 and 3.8 re-run existing tests, do NOT write new tests
- **Bug Condition Format**: Use `**Property 1: Bug Condition** - [Title]` for hover status to work
- **Preservation Format**: Use `**Property 2: Preservation** - [Title]` for hover status to work
