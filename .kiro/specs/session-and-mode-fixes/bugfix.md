# Bugfix Requirements Document

## Introduction

The TADA Tracking System has three critical bugs affecting session management and mixed mode initialization:

1. **Punch In Time Not Restored**: After app restart, punch-in timestamp shows "--:--" instead of the actual time
2. **Logout Not Working**: Logout from dashboard doesn't properly clear session and redirect to login
3. **Mixed Mode Workflow Issue**: Mixed mode starts with private mode workflow (odometer + image) instead of public mode

These bugs impact user experience and data integrity.

## Bug Analysis

### Bug 1: Punch In Time Shows --:-- After App Restart

#### Current Behavior (Defect)

1.1 WHEN user punches in at 09:30 AM THEN the punch-in time is stored in SharedPreferences

1.2 WHEN app is terminated and restarted THEN punchInTimestamp is not restored from SharedPreferences

1.3 WHEN dashboard displays punch-in time THEN it shows "--:--" instead of "09:30 AM"

1.4 WHEN app state is restored THEN isPunchedIn is restored but punchInTimestamp remains null

#### Root Cause

The `restorePunchedInState()` method in `AppStateNotifier` is called in `app.dart` but:
- It only restores `isPunchedIn` boolean flag
- It does NOT restore `punchInTimestamp` from SharedPreferences
- The timestamp is stored during punch-in but never retrieved during restoration

#### Expected Behavior (Correct)

2.1 WHEN user punches in THEN punchInTimestamp is persisted to SharedPreferences

2.2 WHEN app is terminated and restarted THEN punchInTimestamp is restored from SharedPreferences

2.3 WHEN dashboard displays punch-in time THEN it shows the correct time (e.g., "09:30 AM")

2.4 WHEN app state is restored THEN both isPunchedIn and punchInTimestamp are restored

#### Unchanged Behavior (Regression Prevention)

3.1 WHEN user punches out THEN punchInTimestamp is cleared from SharedPreferences

3.2 WHEN user is not punched in THEN punchInTimestamp remains null

3.3 WHEN punch-in time is null THEN dashboard displays "--:--"

---

### Bug 2: Logout Session Not Working Properly From Dashboard

#### Current Behavior (Defect)

2.1 WHEN user clicks logout from profile screen THEN logout dialog appears

2.2 WHEN user confirms logout THEN `appStateProvider.notifier.logout()` is called

2.3 WHEN logout completes THEN user is redirected to login screen

2.4 BUT WHEN user navigates back to dashboard THEN they are still logged in (session not cleared)

2.5 WHEN user tries to logout again THEN the same issue occurs

#### Root Cause

The `logout()` method in `AppStateNotifier` clears SharedPreferences but:
- Does NOT clear the Hive session box (SessionManager)
- Does NOT properly clear all app state
- The router redirect logic may not be triggered properly
- Session token may still be valid in memory

#### Expected Behavior (Correct)

2.1 WHEN user clicks logout THEN logout dialog appears

2.2 WHEN user confirms logout THEN all session data is cleared:
   - SharedPreferences cleared
   - Hive session box cleared
   - App state reset
   - Session token invalidated

2.3 WHEN logout completes THEN user is redirected to login screen

2.4 WHEN user navigates back THEN they cannot access dashboard (auth guard blocks)

2.5 WHEN user tries to access protected routes THEN they are redirected to login

#### Unchanged Behavior (Regression Prevention)

3.1 WHEN user is logged in THEN they can access dashboard

3.2 WHEN user is not logged in THEN they cannot access dashboard

3.3 WHEN user logs in again THEN new session is created

---

### Bug 3: Mixed Mode Starts Same as Private Mode Workflow

#### Current Behavior (Defect)

3.1 WHEN user selects "Mixed Mode" from visit mode selection THEN they are taken to MixedModeStartScreen

3.2 WHEN MixedModeStartScreen is displayed THEN it shows:
   - Odometer reading input field
   - Odometer photo capture button
   - Same workflow as private mode

3.3 WHEN user enters odometer and captures photo THEN mixed mode starts

3.4 BUT WHEN mixed mode active screen is displayed THEN it shows:
   - GPS tracking (public mode feature)
   - Mode switch buttons (public/private)
   - Mixed mode should start in PUBLIC mode, not private

#### Root Cause

The `MixedModeStartScreen` requires odometer input and photo capture before starting:
- This is the private mode workflow
- Mixed mode should start in PUBLIC mode (like public mode start screen)
- User should be able to switch modes during the visit, not before
- The initial odometer reading should only be required for private segments

#### Expected Behavior (Correct)

3.1 WHEN user selects "Mixed Mode" THEN they are taken to MixedModeStartScreen

3.2 WHEN MixedModeStartScreen is displayed THEN it shows:
   - No odometer input required
   - No photo capture required
   - Just a "START MIXED MODE" button
   - Info text explaining they can switch modes during visit

3.3 WHEN user clicks "START MIXED MODE" THEN mixed mode starts in PUBLIC mode

3.4 WHEN mixed mode active screen is displayed THEN:
   - GPS tracking is active (public mode)
   - User can switch to private mode when needed
   - When switching to private mode, user enters odometer and captures photo

3.5 WHEN user switches to private mode THEN:
   - Odometer input is required
   - Photo capture is required
   - Private segment tracking begins

#### Unchanged Behavior (Regression Prevention)

3.1 WHEN user is in public mode THEN GPS tracking is active

3.2 WHEN user is in private mode THEN odometer tracking is active

3.3 WHEN user switches modes THEN segment count is incremented

3.4 WHEN user ends visit THEN all segments are included in submission

---

## Acceptance Criteria - Testable Properties

### Bug 1: Punch In Time Restoration

1. **Round-trip property**: FOR ALL punch-in times, storing to SharedPreferences and restoring SHALL produce identical timestamp

2. **Invariant property**: THE restored punchInTimestamp SHALL be a valid DateTime object

3. **Idempotence property**: IF app is restarted multiple times, THE punchInTimestamp SHALL remain unchanged

4. **Error condition**: IF punch_in_timestamp is corrupted in SharedPreferences, THEN system SHALL handle gracefully and show "--:--"

### Bug 2: Logout Session Clearing

1. **Idempotence property**: IF logout is called multiple times, THE final state SHALL be logged out

2. **Invariant property**: AFTER logout, THE isLoggedIn flag SHALL be false

3. **Invariant property**: AFTER logout, THE user object SHALL be null

4. **Invariant property**: AFTER logout, THE session token SHALL be invalid

5. **Error condition**: IF logout fails, THEN user SHALL be notified with error message

### Bug 3: Mixed Mode Workflow

1. **Invariant property**: WHEN mixed mode starts, THE current mode SHALL be "public"

2. **Invariant property**: WHEN user switches to private mode, THE odometer input SHALL be required

3. **Metamorphic property**: IF user starts mixed mode and switches to private, THEN private segment count SHALL increment

4. **Error condition**: IF user tries to start mixed mode without switching to private, THEN no odometer reading SHALL be required

---

## Implementation Notes

### Bug 1 Fix Location
- File: `lib/providers/app_state_provider.dart`
- Method: `restorePunchedInState()`
- Change: Add restoration of `punchInTimestamp` from SharedPreferences

### Bug 2 Fix Location
- File: `lib/providers/app_state_provider.dart`
- Method: `logout()`
- Change: Add clearing of SessionManager and ensure complete state reset

### Bug 3 Fix Location
- File: `lib/screens/mixed_visits/mixed_mode_start_screen.dart`
- Change: Remove odometer input and photo capture requirements
- File: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
- Change: Ensure mixed mode starts in public mode by default
