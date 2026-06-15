# Testing Instructions for Bug Fixes

**Date**: May 4, 2026  
**Bugs Fixed**: 3  
**Test Cases**: 15+

---

## Pre-Testing Setup

### Prerequisites
- Flutter development environment set up
- Device or emulator ready
- App can be built and run
- Test user credentials available

### Build Instructions
```bash
# Clean build
flutter clean
flutter pub get

# Run app
flutter run

# Or build APK
flutter build apk --release
```

---

## Bug 1: Punch In Time Restoration

### Test Case 1.1: Punch In Time Displays Correctly After Restart

**Steps**:
1. Launch app and login
2. Navigate to Attendance screen
3. Click "Punch In" button
4. Note the exact time displayed (e.g., "09:30 AM")
5. Verify punch-in time shows in dashboard header
6. Force close app (swipe from recent apps or kill process)
7. Relaunch app
8. Navigate to dashboard
9. Check punch-in time in header

**Expected Result**:
- ✅ Punch-in time displays correctly (same as step 4)
- ✅ Time is NOT "--:--"
- ✅ Time persists across app restart

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 1.2: Punch In Time Clears After Punch Out

**Steps**:
1. Punch in (from Test 1.1)
2. Navigate to dashboard
3. Verify punch-in time displays
4. Click punch out button
5. Confirm punch out
6. Verify punch-in time now shows "--:--"
7. Force close app
8. Relaunch app
9. Navigate to dashboard

**Expected Result**:
- ✅ Punch-in time shows "--:--" after punch out
- ✅ Time remains cleared after app restart
- ✅ isPunchedIn flag is false

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 1.3: Multiple Punch In/Out Cycles

**Steps**:
1. Punch in at 09:00 AM
2. Restart app
3. Verify time shows 09:00 AM
4. Punch out
5. Restart app
6. Verify time shows "--:--"
7. Punch in at 02:30 PM
8. Restart app
9. Verify time shows 02:30 PM

**Expected Result**:
- ✅ All punch-in times display correctly
- ✅ All punch-out clears correctly
- ✅ No data corruption

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 1.4: Edge Case - Corrupted Timestamp

**Steps**:
1. Manually corrupt SharedPreferences (if possible in test environment)
2. Set `is_punched_in` to true but `punch_in_timestamp` to invalid value
3. Restart app
4. Navigate to dashboard

**Expected Result**:
- ✅ App doesn't crash
- ✅ Punch-in time shows "--:--"
- ✅ Flag is automatically cleared
- ✅ Error logged to console

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

## Bug 2: Logout Session Clearing

### Test Case 2.1: Logout Clears Session and Redirects

**Steps**:
1. Launch app and login with valid credentials
2. Navigate to dashboard
3. Verify you can see user name and punch-in button
4. Click profile icon or navigate to profile screen
5. Scroll to bottom and click "Logout" button
6. Confirm logout in dialog
7. Verify redirected to login screen

**Expected Result**:
- ✅ Redirected to login screen
- ✅ Login screen is displayed
- ✅ No errors in console

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 2.2: Cannot Access Dashboard After Logout

**Steps**:
1. Complete Test 2.1 (logout)
2. Try to navigate back to dashboard (use back button or direct navigation)
3. Observe what happens

**Expected Result**:
- ✅ Cannot access dashboard
- ✅ Redirected back to login screen
- ✅ Auth guard blocks access

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 2.3: Login After Logout Works Correctly

**Steps**:
1. Complete Test 2.1 (logout)
2. You should be on login screen
3. Enter valid credentials
4. Click login
5. Verify redirected to dashboard
6. Verify user name displays correctly
7. Verify punch-in button is available

**Expected Result**:
- ✅ Login succeeds
- ✅ New session created
- ✅ Dashboard displays correctly
- ✅ All features work

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 2.4: Multiple Logout/Login Cycles

**Steps**:
1. Login
2. Logout
3. Login again
4. Logout again
5. Login again
6. Verify everything works

**Expected Result**:
- ✅ All cycles complete successfully
- ✅ No session conflicts
- ✅ No data corruption

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 2.5: Logout While Punched In

**Steps**:
1. Login
2. Punch in
3. Navigate to profile
4. Click logout
5. Confirm logout
6. Verify redirected to login
7. Login again
8. Verify punch-in status is cleared

**Expected Result**:
- ✅ Logout succeeds
- ✅ Punch-in status cleared
- ✅ New session starts fresh

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

## Bug 3: Mixed Mode Workflow

### Test Case 3.1: Mixed Mode Start Screen Has No Odometer Input

**Steps**:
1. Login and punch in
2. Click "Out for Visit" button
3. Select "Mixed Mode" from visit mode selection
4. Observe MixedModeStartScreen

**Expected Result**:
- ✅ No odometer input field visible
- ✅ No photo capture button visible
- ✅ Info box explains workflow
- ✅ Features list visible
- ✅ "START MIXED MODE" button visible

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 3.2: Mixed Mode Starts in Public Mode

**Steps**:
1. Complete Test 3.1
2. Click "START MIXED MODE" button
3. Wait for mixed mode active screen to load
4. Observe the mode indicator

**Expected Result**:
- ✅ Mixed mode active screen loads
- ✅ Mode indicator shows "PUBLIC"
- ✅ GPS tracking is active
- ✅ Map shows location points
- ✅ Public segment count is 0
- ✅ Private segment count is 0

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 3.3: Switch to Private Mode Requires Odometer

**Steps**:
1. Complete Test 3.2 (mixed mode active in public mode)
2. Click "Private" button to switch modes
3. Observe what happens

**Expected Result**:
- ✅ Navigation to private mode setup screen
- ✅ Odometer input field visible
- ✅ Photo capture button visible
- ✅ User must enter odometer and capture photo

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 3.4: Segment Counts Increment Correctly

**Steps**:
1. Start mixed mode in public mode
2. Track for 30 seconds
3. Switch to private mode
4. Enter odometer and capture photo
5. Observe segment counts
6. Switch back to public mode
7. Observe segment counts again

**Expected Result**:
- ✅ After first switch: Public=0, Private=1
- ✅ After second switch: Public=1, Private=1
- ✅ Segment counts increment correctly
- ✅ Mode indicator updates

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 3.5: End Mixed Mode Visit

**Steps**:
1. Complete Test 3.4 (mixed mode with segments)
2. Click "End Mixed Mode" button
3. Observe mixed mode end screen

**Expected Result**:
- ✅ End screen loads
- ✅ Shows all segments
- ✅ Shows total distance
- ✅ Shows duration
- ✅ Shows public and private segment counts

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

## Integration Tests

### Test Case 4.1: Complete User Journey

**Steps**:
1. Launch app
2. Login
3. Punch in
4. Start mixed mode visit
5. Track in public mode for 1 minute
6. Switch to private mode
7. Enter odometer and capture photo
8. Switch back to public mode
9. Track for 1 minute
10. End visit
11. Submit visit
12. Punch out
13. Logout
14. Restart app
15. Login again

**Expected Result**:
- ✅ All steps complete successfully
- ✅ No errors or crashes
- ✅ Data persists correctly
- ✅ Session restored correctly

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

## Performance Tests

### Test Case 5.1: App Performance After Multiple Restarts

**Steps**:
1. Launch app
2. Perform various actions (punch in, start visit, etc.)
3. Force close app
4. Relaunch app
5. Repeat 5 times
6. Monitor for memory leaks or performance degradation

**Expected Result**:
- ✅ App launches quickly each time
- ✅ No memory leaks
- ✅ No performance degradation
- ✅ All data persists correctly

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

## Regression Tests

### Test Case 6.1: Public Mode Still Works

**Steps**:
1. Login and punch in
2. Start public mode visit
3. Track for 1 minute
4. End visit
5. Submit visit

**Expected Result**:
- ✅ Public mode works as before
- ✅ GPS tracking works
- ✅ Distance calculated correctly
- ✅ Submission succeeds

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

### Test Case 6.2: Private Mode Still Works

**Steps**:
1. Login and punch in
2. Start private mode visit
3. Enter odometer and capture photo
4. Track for 1 minute
5. End visit
6. Submit visit

**Expected Result**:
- ✅ Private mode works as before
- ✅ Odometer tracking works
- ✅ Photo capture works
- ✅ Submission succeeds

**Actual Result**:
- [ ] Pass
- [ ] Fail (describe issue)

---

## Test Summary

### Test Results
- Total Test Cases: 15+
- Passed: ___
- Failed: ___
- Blocked: ___

### Issues Found
(List any issues found during testing)

1. Issue: ___
   - Severity: High/Medium/Low
   - Steps to Reproduce: ___
   - Expected: ___
   - Actual: ___

---

## Sign-Off

**Tested By**: _______________  
**Date**: _______________  
**Status**: ✅ PASS / ❌ FAIL  

**Comments**:
_______________________________________________________________________________

---

## Appendix: Debug Commands

### View SharedPreferences
```bash
# Android
adb shell "run-as com.example.tada_tracking_system cat /data/data/com.example.tada_tracking_system/shared_prefs/FlutterSharedPreferences.xml"

# iOS
# Use Xcode or simulator file browser
```

### View Hive Database
```dart
// In app code
final box = Hive.box('session');
print('Session box contents: ${box.toMap()}');
```

### View Console Logs
```bash
# Flutter logs
flutter logs

# Filter for specific tags
flutter logs | grep "AppStateNotifier"
```

### Clear App Data
```bash
# Android
adb shell pm clear com.example.tada_tracking_system

# iOS
# Delete app and reinstall
```

---

## Notes

- All tests should be performed on both Android and iOS if possible
- Test on both physical devices and emulators
- Test with different network conditions (WiFi, 4G, offline)
- Test with different device configurations (screen sizes, orientations)
- Document any issues found with screenshots if possible
