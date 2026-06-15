# Mixed Mode Complete Test Guide

## Overview
This guide provides step-by-step instructions to test the complete mixed mode flow from start to BI submission.

## Prerequisites
- App is compiled and running
- User is logged in
- Device has GPS enabled
- Internet connection available

---

## Test Scenario 1: Basic Mixed Mode Flow (Private → Public → Private → End)

### Step 1: Navigate to Mixed Mode Start Screen
1. From dashboard, click "Visit Mode Selection"
2. Select "Mixed Mode"
3. You should see the "Mixed Mode Setup" screen

**Expected Result:**
- Screen shows "Mixed Mode Visit" header
- Info box explains: "Mixed mode starts in Private Mode. You can switch to Public Mode during the visit."
- Odometer input field is visible
- Optional photo capture button is visible

### Step 2: Enter Starting Odometer Reading
1. Enter a valid odometer reading (e.g., 4524.91)
2. Optionally capture odometer photo (tap camera icon)
3. Click "START MIXED MODE" button

**Expected Logs:**
```
🚀 STARTING MIXED MODE VISIT
═══════════════════════════════════════════════════════════════
📍 Start Odometer: 4524.91 km
🕐 Start Time: 2026-05-04 15:17:00.113170
─────────────────────────────────────────────────────────────
🔄 [AppStateNotifier] startVisit called with type: VisitType.mixed
✓ [AppStateNotifier] State updated:
   • currentVisitType: VisitType.mixed
   • activeVisitId: 18b15a8e-d722-479b-a108-92f80299957a
   • visitStatus: VisitStatus.active
✓ [MixedModeStartScreen] Verified state:
   • currentVisitType: VisitType.mixed
   • activeVisitId: 18b15a8e-d722-479b-a108-92f80299957a
   • visitStatus: VisitStatus.active
✓ [MixedModeStartScreen] Navigating to active screen with odometer: 4524.91
✓ [Router] User on mixed mode route: /mixed-mode-active (no redirect)
```

**Expected Result:**
- App navigates to "Mixed Mode Active" screen (NOT back to start screen)
- Timer starts counting from 00:00:00
- Map displays with GPS tracking
- Mode indicator shows "PRIVATE"
- Public Segments: 0
- Private Segments: 0

### Step 3: Verify Active Screen Components
1. Check timer is incrementing
2. Check map is showing location points
3. Check GPS distance is increasing
4. Check current mode is "PRIVATE"

**Expected Result:**
- Timer increments every second
- Map shows route with location points
- GPS distance increases as you move
- Mode indicator shows "PRIVATE" with red background

### Step 4: Switch to PUBLIC Mode
1. Click "Public" button
2. 3-field dialog appears with:
   - Last Odometer Number input
   - Current Location Name input
   - Destination Location Name input

**Expected Dialog:**
```
Switch to PUBLIC Mode
─────────────────────────────────────────────────────────────
Last Odometer Number (km): [input field]
Current Location Name: [input field] ✓ (shows coordinates)
Destination Location Name: [input field] ✓ (shows coordinates)
─────────────────────────────────────────────────────────────
[Cancel] [Start PUBLIC Mode]
```

### Step 5: Fill PUBLIC Mode Dialog
1. Enter Last Odometer: 4525.5 (must be > 4524.91)
2. Enter Current Location: "Downtown Market"
3. Enter Destination Location: "Airport Terminal"
4. Click "Start PUBLIC Mode"

**Expected Logs:**
```
═══════════════════════════════════════════════════════════════
🚀 SWITCHED TO PUBLIC MODE
═══════════════════════════════════════════════════════════════
📍 Last Odometer: 4525.50 km
📍 Current Location: Downtown Market
   Coordinates: 28.6139, 77.2090
📍 Destination Location: Airport Terminal
   Coordinates: 28.5721, 77.1884
🔄 Private Segments: 1
═══════════════════════════════════════════════════════════════
```

**Expected Result:**
- Mode switches to "PUBLIC" (blue background)
- Private Segments increments to 1
- Public Segments remains 0
- Success notification shows location names

### Step 6: Switch Back to PRIVATE Mode
1. Click "Private" button
2. No dialog appears (immediate switch)

**Expected Logs:**
```
═══════════════════════════════════════════════════════════════
🔄 SWITCHED TO PRIVATE MODE
═══════════════════════════════════════════════════════════════
🔄 Public Segments: 1
═══════════════════════════════════════════════════════════════
```

**Expected Result:**
- Mode switches to "PRIVATE" (red background)
- Public Segments increments to 1
- Private Segments remains 1
- Success notification shows "Switched to PRIVATE mode"

### Step 7: End Mixed Mode Visit
1. Click "End Mixed Mode" button
2. You should navigate to "End Mixed Mode" screen

**Expected Logs:**
```
═══════════════════════════════════════════════════════════════
🛑 END VISIT SESSION INITIATED - MIXED MODE
═══════════════════════════════════════════════════════════════
⏱️  DURATION: 0h 5m 23s
📍 TOTAL DISTANCE: 2.45 km
📊 LOCATION POINTS COLLECTED: 47
🚀 AVERAGE SPEED: 28.5 km/h
📌 CURRENT ADDRESS: Downtown Market
🎯 locationTracking totalDistance: 2450.5 meters
─────────────────────────────────────────────────────────────
🔄 SEGMENT INFORMATION:
   • Public Segments: 1
   • Private Segments: 1
   • Current Mode: PUBLIC
─────────────────────────────────────────────────────────────
🏍️  START ODOMETER: 4524.91 km
🕐 START TIME: 2026-05-04 15:17:00.113170
═══════════════════════════════════════════════════════════════
```

**Expected Result:**
- "End Mixed Mode" screen displays
- Shows GPS distance, public segments, private segments, duration
- Ending odometer input field is visible
- End button is ready

### Step 8: Enter Ending Odometer
1. Enter ending odometer: 4527.36 (must be > 4524.91)
2. Click "End Mixed Mode" button

**Expected Result:**
- App navigates to "Segment Summary" screen
- Shows odometer distance: 2.45 km
- Shows GPS distance: 2.45 km
- Shows reimbursement breakdown:
  - Public: 1 segment × 1.0/km = 1.0 km × 1.0 = ₹1.00
  - Private: 1 segment × 5.0/km = 1.45 km × 5.0 = ₹7.25
  - Total: ₹8.25

### Step 9: Proceed to Verification
1. Click "Proceed to Verification" button

**Expected Result:**
- App navigates to "Verification" screen
- Shows variance calculation:
  - Variance = ((2.45 - 2.45) / 2.45) × 100 = 0%
  - Status: "Within Tolerance (±15%)"
- Shows verification details

### Step 10: Proceed to Final Summary
1. Click "Proceed to Final Summary" button

**Expected Result:**
- App navigates to "Final Summary" screen
- Shows complete visit data
- Shows reimbursement breakdown
- Shows variance and verification status

### Step 11: Submit to BI
1. Click "Submit to BI" button

**Expected Result:**
- App shows submission confirmation
- Navigates to dashboard
- Visit is cleared from active state

---

## Test Scenario 2: Auto-Resume During Mixed Mode

### Step 1: Start Mixed Mode (as in Scenario 1, Steps 1-3)
1. Navigate to mixed mode start screen
2. Enter odometer and click "START MIXED MODE"
3. Wait for active screen to load
4. Verify timer is running and map is showing

### Step 2: Background the App
1. Press home button or use app switcher to background the app
2. Wait 5-10 seconds

### Step 3: Reopen the App
1. Tap app icon to reopen
2. App should show splash screen briefly

**Expected Logs:**
```
⏳ [Router] Waiting for app initialization...
🔍 [Router] Checking visit type: VisitType.mixed (activeVisitId: 18b15a8e-d722-479b-a108-92f80299957a)
✓ [Router] Detected MIXED mode, routing to: /mixed-mode-active
```

**Expected Result:**
- App auto-resumes to mixed mode active screen
- Timer continues from where it left off
- Map shows previous route
- Mode is still "PRIVATE"
- Segment counters are preserved

### Step 4: Continue Visit
1. Verify timer is still running
2. Verify map is still tracking
3. Switch modes and end visit as in Scenario 1

---

## Test Scenario 3: Validation Tests

### Test 3.1: Invalid Odometer on Start Screen
1. Enter odometer: -100 (negative)
2. Click "START MIXED MODE"

**Expected Result:**
- Error message: "Please enter a valid odometer reading"
- Button remains enabled
- Screen doesn't navigate

### Test 3.2: Empty Odometer on Start Screen
1. Leave odometer empty
2. Click "START MIXED MODE"

**Expected Result:**
- Error message: "Starting odometer reading is required"
- Button remains enabled
- Screen doesn't navigate

### Test 3.3: Invalid Last Odometer in PUBLIC Dialog
1. Switch to PUBLIC mode
2. Enter Last Odometer: 4524.00 (less than start 4524.91)
3. Click "Start PUBLIC Mode"

**Expected Result:**
- Error message: "Odometer must be greater than start reading"
- Dialog remains open
- Button remains enabled

### Test 3.4: Empty Location Names in PUBLIC Dialog
1. Switch to PUBLIC mode
2. Leave Current Location empty
3. Click "Start PUBLIC Mode"

**Expected Result:**
- Error message: "Please enter current location name"
- Dialog remains open
- Button remains enabled

### Test 3.5: Invalid End Odometer
1. End visit
2. Enter End Odometer: 4524.00 (less than start 4524.91)
3. Click "End Mixed Mode"

**Expected Result:**
- Error message: "Please enter a valid odometer reading"
- Button remains enabled
- Screen doesn't navigate

---

## Test Scenario 4: Variance Calculation Tests

### Test 4.1: Perfect Match (0% Variance)
- Start Odometer: 4524.91
- End Odometer: 4527.36
- Odometer Distance: 2.45 km
- GPS Distance: 2.45 km
- Expected Variance: 0%
- Expected Status: "Within Tolerance"

### Test 4.2: GPS Less Than Odometer (Negative Variance)
- Start Odometer: 4524.91
- End Odometer: 4527.36
- Odometer Distance: 2.45 km
- GPS Distance: 2.30 km
- Expected Variance: ((2.45 - 2.30) / 2.45) × 100 = 6.12%
- Expected Status: "Within Tolerance"

### Test 4.3: GPS More Than Odometer (Positive Variance)
- Start Odometer: 4524.91
- End Odometer: 4527.36
- Odometer Distance: 2.45 km
- GPS Distance: 2.60 km
- Expected Variance: ((2.45 - 2.60) / 2.45) × 100 = -6.12%
- Expected Status: "Within Tolerance"

### Test 4.4: Variance Exceeds Tolerance (>15%)
- Start Odometer: 4524.91
- End Odometer: 4527.36
- Odometer Distance: 2.45 km
- GPS Distance: 2.00 km
- Expected Variance: ((2.45 - 2.00) / 2.45) × 100 = 18.37%
- Expected Status: "Exceeds Tolerance - Exception Flagged"

---

## Debugging Checklist

If tests fail, check:

### Router Issues
- [ ] Check logs for "🔍 [Router] Checking visit type"
- [ ] Verify `currentVisitType` is `VisitType.mixed`
- [ ] Verify `activeVisitId` is not null
- [ ] Check for "✓ [Router] User on mixed mode route" message

### State Management Issues
- [ ] Check logs for "🔄 [AppStateNotifier] startVisit called"
- [ ] Verify state is updated with correct `currentVisitType`
- [ ] Verify `activeVisitId` is generated
- [ ] Check SharedPreferences persistence logs

### Navigation Issues
- [ ] Check if app navigates to `/mixed-mode-active` (not `/active-visit`)
- [ ] Verify parameters are passed correctly
- [ ] Check for any error messages in logs

### GPS Tracking Issues
- [ ] Verify location permissions are granted
- [ ] Check if GPS is enabled on device
- [ ] Verify location points are being collected
- [ ] Check for "Location tracking session started" log

### Mode Switching Issues
- [ ] Verify segment counters increment correctly
- [ ] Check that CURRENT mode is incremented before switching
- [ ] Verify mode indicator updates
- [ ] Check for mode switch logs

### Calculation Issues
- [ ] Verify variance formula: `((odometer - gps) / odometer) * 100`
- [ ] Check reimbursement rates: Public 1.0/km, Private 5.0/km
- [ ] Verify segment distances are calculated correctly
- [ ] Check for calculation logs in verification screen

---

## Expected Reimbursement Calculation

For a mixed mode visit with:
- Start Odometer: 4524.91 km
- End Odometer: 4527.36 km
- Odometer Distance: 2.45 km
- Public Segments: 1
- Private Segments: 1

**Calculation:**
1. Total distance: 2.45 km
2. Average distance per segment: 2.45 / 2 = 1.225 km per segment
3. Public reimbursement: 1.225 km × ₹1.0/km = ₹1.225
4. Private reimbursement: 1.225 km × ₹5.0/km = ₹6.125
5. Total reimbursement: ₹1.225 + ₹6.125 = ₹7.35

**Note:** Actual calculation may vary based on segment-specific distances if implemented.

---

## Success Criteria

✅ All tests pass
✅ No compilation errors
✅ No runtime errors
✅ All logs show expected messages
✅ Navigation flows correctly
✅ State is preserved on auto-resume
✅ Calculations are accurate
✅ Validation works correctly
✅ BI submission completes successfully
