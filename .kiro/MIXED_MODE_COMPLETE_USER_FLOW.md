# MIXED MODE - COMPLETE USER FLOW (START TO BI SUBMISSION)

## OVERVIEW
Mixed mode allows users to switch between PRIVATE and PUBLIC modes during a single visit. The visit starts in PRIVATE mode and can be switched to PUBLIC mode (and back) as needed. All GPS data is collected continuously in the background.

---

## COMPLETE FLOW DIAGRAM

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         MIXED MODE USER JOURNEY                             │
└─────────────────────────────────────────────────────────────────────────────┘

STEP 1: DASHBOARD
├─ User clicks "Mixed Mode" button
└─ Routes to: /mixed-mode-start

STEP 2: MIXED MODE START SCREEN (/mixed-mode-start)
├─ User enters starting odometer reading (required)
├─ User optionally captures odometer photo (OCR extraction)
├─ Validation:
│  ├─ Odometer must be > 0 and < 999999
│  ├─ If photo captured, manual input must match OCR reading (±0.01 km)
│  └─ Error shown if validation fails
├─ User clicks "START MIXED MODE" button
├─ Action:
│  ├─ Call: ref.read(appStateProvider.notifier).startVisit(VisitType.mixed)
│  ├─ Sets: activeVisitId (UUID), currentVisitType = MIXED, visitStatus = ACTIVE
│  ├─ Persists to SharedPreferences for auto-resume
│  ├─ Wait 500ms for state propagation
│  └─ Navigate to: /mixed-mode-active with {startOdometer, startTime}
└─ Routes to: /mixed-mode-active

STEP 3: MIXED MODE ACTIVE SCREEN (/mixed-mode-active)
├─ Initialization:
│  ├─ Start stopwatch for duration tracking
│  ├─ Initialize: _currentMode = 'private' (ALWAYS starts PRIVATE)
│  ├─ Initialize: _publicSegments = 0, _privateSegments = 0
│  ├─ In postFrameCallback:
│  │  ├─ Read app state (activeVisitId, currentVisitType)
│  │  ├─ Call: visitRouteTrackerProvider.startSession()
│  │  │  ├─ Check if NEW or RESUMED session
│  │  │  ├─ If NEW: Clear trail, reset Kalman filter
│  │  │  ├─ If RESUMED: Restore GPS points from storage
│  │  │  ├─ Request location permissions
│  │  │  ├─ Start background service for GPS tracking
│  │  │  └─ Setup listener for location updates
│  │  └─ Print comprehensive logging
│  └─ Watch providers: visitRouteTrackerProvider, locationTrackingProvider
│
├─ UI Display:
│  ├─ Timer showing elapsed time
│  ├─ Map widget showing GPS route (real-time updates)
│  ├─ GPS Distance card (from route.totalKm)
│  ├─ Stats card (speed, points, address)
│  ├─ Current Mode indicator (PRIVATE/PUBLIC with color)
│  ├─ Segment counters (Public/Private)
│  ├─ Mode switch buttons (Public/Private)
│  └─ End Mixed Mode button
│
├─ GPS DATA COLLECTION (Background):
│  ├─ Background service sends location updates
│  ├─ visitRouteTrackerProvider listener receives updates
│  ├─ For each location:
│  │  ├─ Check for duplicates (< 1m distance)
│  │  ├─ Check for outliers (unrealistic speed > 200m/s)
│  │  ├─ Check for GPS drift (heading change > 90° in < 1s)
│  │  ├─ If valid: Add to state.points
│  │  ├─ If > 500 points: Prune oldest points
│  │  ├─ Every 5 points: Batch write to Hive storage
│  │  └─ Update totalKm calculation
│  └─ Continuous until visit ends
│
├─ MODE SWITCHING (User Action):
│  ├─ User clicks "Public" or "Private" button
│  ├─ If already in that mode: Button disabled (no action)
│  ├─ If switching:
│  │  ├─ Show mode switch dialog
│  │  ├─ Dialog asks for "Current Odometer Reading"
│  │  ├─ Validation:
│  │  │  ├─ Must not be empty
│  │  │  ├─ Must be valid number
│  │  │  ├─ Must be > start odometer
│  │  │  └─ Error shown if invalid
│  │  ├─ On submit:
│  │  │  ├─ Increment CURRENT mode's segment counter
│  │  │  │  ├─ If switching FROM private: _privateSegments++
│  │  │  │  └─ If switching FROM public: _publicSegments++
│  │  │  ├─ Switch to new mode: _currentMode = newMode
│  │  │  ├─ Show success notification
│  │  │  └─ If switching TO public: Show travel cost dialog
│  │  └─ Travel cost dialog (if switching to PUBLIC):
│  │     ├─ Ask for "Travel Cost" (₹)
│  │     ├─ Validation: Must be non-negative number
│  │     ├─ On confirm: Show success notification
│  │     └─ Close dialog
│  └─ User can switch multiple times during visit
│
└─ User clicks "End Mixed Mode" button
   └─ Routes to: /mixed-mode-end

STEP 4: MIXED MODE END SCREEN (/mixed-mode-end)
├─ Display summary:
│  ├─ GPS Distance (from route.totalKm)
│  ├─ Public Segments count
│  ├─ Private Segments count
│  ├─ Duration (from stopwatch)
│  └─ All read-only
├─ User enters "Ending Odometer Reading" (required)
├─ Validation:
│  ├─ Must not be empty
│  ├─ Must be valid number
│  ├─ Must be >= start odometer
│  └─ Error shown if invalid
├─ User clicks "End Mixed Mode" button
├─ Action:
│  ├─ Stop stopwatch
│  ├─ Stop location tracking: visitRouteTrackerProvider.stopSession(clearSession: false)
│  ├─ Flush remaining GPS points to storage
│  ├─ Calculate: odometerDistance = endOdometer - startOdometer
│  └─ Navigate with data: {startOdometer, endOdometer, totalDistance, publicSegments, privateSegments, duration}
└─ Routes to: /mixed-mode-segment-summary

STEP 5: MIXED MODE SEGMENT SUMMARY SCREEN (/mixed-mode-segment-summary)
├─ Display odometer details:
│  ├─ Starting Odometer
│  ├─ Ending Odometer
│  └─ Odometer Distance (calculated: end - start)
├─ Display distance comparison:
│  ├─ GPS Distance (from route)
│  └─ Odometer Distance (calculated)
├─ Display segment breakdown:
│  ├─ Public Segments count
│  └─ Private Segments count
├─ Display reimbursement breakdown:
│  ├─ Public Segment Distance = totalDistance × (publicSegments / totalSegments)
│  ├─ Public Reimbursement = publicDistance × ₹1.0/km
│  ├─ Private Segment Distance = totalDistance × (privateSegments / totalSegments)
│  ├─ Private Reimbursement = privateDistance × ₹5.0/km
│  └─ Total Reimbursement = publicReimbursement + privateReimbursement
├─ Display duration
├─ User clicks "Proceed to Verification" button
└─ Routes to: /mixed-mode-verification

STEP 6: MIXED MODE VERIFICATION SCREEN (/mixed-mode-verification)
├─ On init: Automatically perform verification
├─ Verification logic:
│  ├─ Calculate: odometerDistance = endOdometer - startOdometer
│  ├─ Calculate: variance = ((odometerDistance - gpsDistance) / odometerDistance) × 100
│  │  └─ Shows percentage difference from odometer reading
│  ├─ Check: isWithinTolerance = variance.abs() <= 15%
│  ├─ Set: verificationStatus = isWithinTolerance ? 'approved' : 'flagged'
│  └─ Show notification: Success if approved, Warning if flagged
├─ Display verification results:
│  ├─ Odometer Distance
│  ├─ GPS Distance
│  ├─ Variance percentage (with color: green if approved, orange if flagged)
│  ├─ Verification status box:
│  │  ├─ If approved: "Verification Passed - Variance within tolerance (±15%)"
│  │  └─ If flagged: "Variance Detected - Exception will be created"
│  ├─ Public Segments count
│  └─ Private Segments count
├─ User clicks "Proceed to Summary" button
└─ Routes to: /mixed-mode-final-summary

STEP 7: MIXED MODE FINAL SUMMARY SCREEN (/mixed-mode-final-summary)
├─ Display complete visit summary:
│  ├─ Mode: "Mixed / Multi-segment"
│  ├─ Odometer Distance
│  ├─ GPS Distance
│  ├─ Variance percentage (with color based on status)
│  ├─ Duration
│  ├─ Public Segments with icon
│  ├─ Private Segments with icon
│  └─ If variance flagged: Info box "Exception created for review"
├─ User clicks "Submit to BI" button
├─ Action:
│  ├─ Set: _isSubmitting = true (show loading spinner)
│  ├─ Get current visit from app state
│  ├─ If visit.endTime is null:
│  │  ├─ Set: endTime = DateTime.now()
│  │  ├─ Set: status = VisitStatus.completed
│  │  └─ Set: totalGpsDistance = widget.totalDistance
│  ├─ Call: BISubmissionService.submitVisitToBI()
│  │  ├─ Builds visit payload with all data
│  │  ├─ Submits to backend API
│  │  ├─ Returns: {success, message, hasExceptions, exceptionCount}
│  │  └─ If variance flagged: Creates exception record
│  ├─ If submission fails: Show error, set _isSubmitting = false
│  ├─ If submission succeeds:
│  │  ├─ Clear location tracking: visitRouteTrackerProvider.clear()
│  │  ├─ End visit in app state: appStateProvider.endVisit()
│  │  │  ├─ Sets: activeVisitId = null
│  │  │  ├─ Sets: currentVisit = null
│  │  │  ├─ Sets: currentVisitType = null
│  │  │  ├─ Sets: visitStatus = VisitStatus.completed
│  │  │  └─ Clears SharedPreferences
│  │  ├─ Show success notification:
│  │  │  ├─ If no exceptions: "Visit submitted successfully"
│  │  │  └─ If exceptions: "Visit submitted with X exception(s) for review"
│  │  ├─ Wait 1000ms for state propagation
│  │  └─ Navigate to: /dashboard (using context.go)
│  └─ Router redirect evaluates:
│     ├─ activeVisitId is now null
│     ├─ User is logged in
│     └─ Route to dashboard is allowed
└─ Routes to: /dashboard

STEP 8: DASHBOARD
├─ Visit is complete and submitted
├─ User can start new visit or view analytics
└─ End of flow
```

---

## DATA FLOW SUMMARY

### State Management (Riverpod)
```
appStateProvider
├─ activeVisitId: UUID (set on start, cleared on submit)
├─ currentVisitType: VisitType.mixed
├─ currentVisit: Visit object (populated during visit)
├─ visitStatus: VisitStatus.active → completed
├─ user: User object (from login)
└─ deviceId: Device identifier

visitRouteTrackerProvider
├─ points: List<LocationData> (GPS coordinates)
├─ totalKm: Calculated distance from points
└─ Persisted to Hive for crash recovery

locationTrackingProvider
├─ averageSpeed: Calculated from GPS points
├─ totalDistance: In meters
├─ currentAddress: Reverse geocoded
└─ error: Any tracking errors
```

### Data Passed Between Screens
```
/mixed-mode-start → /mixed-mode-active
├─ startOdometer: double
└─ startTime: DateTime

/mixed-mode-active → /mixed-mode-end
├─ startOdometer: double
├─ startTime: DateTime
├─ totalDistance: double (from GPS)
├─ publicSegments: int
├─ privateSegments: int
└─ duration: int (seconds)

/mixed-mode-end → /mixed-mode-segment-summary
├─ startOdometer: double
├─ endOdometer: double (user input)
├─ totalDistance: double
├─ publicSegments: int
├─ privateSegments: int
└─ duration: int

/mixed-mode-segment-summary → /mixed-mode-verification
├─ (same as above)

/mixed-mode-verification → /mixed-mode-final-summary
├─ (same as above)
├─ variance: double (calculated)
└─ verificationStatus: string ('approved' or 'flagged')

/mixed-mode-final-summary → /dashboard
├─ Visit submitted to BI
├─ activeVisitId cleared
└─ User returned to dashboard
```

---

## KEY CALCULATIONS

### Segment Distance Allocation
```dart
totalSegments = publicSegments + privateSegments
publicDistance = totalDistance × (publicSegments / totalSegments)
privateDistance = totalDistance × (privateSegments / totalSegments)
```

### Reimbursement Calculation
```dart
publicReimbursement = publicDistance × ₹1.0/km
privateReimbursement = privateDistance × ₹5.0/km
totalReimbursement = publicReimbursement + privateReimbursement
```

### Variance Calculation
```dart
odometerDistance = endOdometer - startOdometer
variance = ((odometerDistance - gpsDistance) / odometerDistance) × 100

// Interpretation:
// variance > 0: GPS distance is less than odometer (conservative)
// variance < 0: GPS distance is more than odometer (aggressive)
// |variance| <= 15%: Within tolerance (approved)
// |variance| > 15%: Exceeds tolerance (flagged for exception)
```

---

## VALIDATION RULES

### Start Screen
- Odometer: Required, 0 < value < 999999
- Photo: Optional, but if captured, manual input must match OCR (±0.01 km)

### Mode Switch Dialog
- Odometer: Required, must be > start odometer
- Travel Cost (if switching to PUBLIC): Required, >= 0

### End Screen
- Ending Odometer: Required, must be >= start odometer

### Verification
- Variance: Calculated automatically
- Tolerance: ±15% (hardcoded)
- Status: 'approved' if within tolerance, 'flagged' if exceeds

---

## ERROR HANDLING

### At Each Step
1. **Start Screen**: Validation errors shown inline
2. **Active Screen**: GPS errors displayed in error widget
3. **End Screen**: Validation errors shown inline
4. **Segment Summary**: No errors (display only)
5. **Verification**: Automatic, shows warning if flagged
6. **Final Summary**: Submission errors shown with retry option
7. **BI Submission**: Network errors handled with fallback

### Recovery
- GPS tracking persisted to Hive (crash recovery)
- Session state persisted to SharedPreferences (app restart recovery)
- Auto-resume on app restart if activeVisitId exists

---

## BACKGROUND PROCESSES

### GPS Tracking (Continuous)
- Background service runs in foreground
- Sends location updates every ~5-10 seconds
- Listener processes updates in real-time
- Batch writes to storage every 5 points
- Outlier detection filters invalid points
- Kalman filtering smooths GPS noise

### State Synchronization
- Riverpod watches providers for changes
- UI rebuilds on state changes
- Map updates in real-time as GPS points arrive
- Distance recalculated on each new point

---

## SUBMISSION TO BI

### Final Submission Process
1. **Payload Building**:
   - Visit object with all data
   - Officer ID from user
   - Device ID from app state
   - Timestamp from server

2. **API Call**:
   - POST to BI backend
   - Includes all visit data
   - Creates exception if variance flagged

3. **Response Handling**:
   - Success: Clear state, navigate to dashboard
   - Failure: Show error, allow retry
   - Exceptions: Noted in response for branch review

4. **State Cleanup**:
   - Clear activeVisitId
   - Clear currentVisit
   - Clear GPS points from memory
   - Clear session from SharedPreferences
   - Reset app state

---

## CURRENT IMPLEMENTATION STATUS

✅ **Working**:
- Mode switching with segment counting
- Odometer validation
- GPS data collection and distance calculation
- Variance calculation with correct formula
- Reimbursement breakdown calculation
- Navigation flow through all screens
- State management and persistence
- Background GPS tracking

⚠️ **Needs Backend Integration**:
- Mode switch validation against last recorded reading
- Travel cost validation against backend rules
- Exception creation and tracking
- Detailed segment data persistence
- BI submission API integration

---

## TESTING CHECKLIST

- [ ] Start mixed mode with valid odometer
- [ ] Verify GPS tracking starts in background
- [ ] Switch from PRIVATE to PUBLIC (verify segment counter)
- [ ] Switch from PUBLIC to PRIVATE (verify segment counter)
- [ ] Verify mode switch dialog validation
- [ ] Verify travel cost dialog appears when switching to PUBLIC
- [ ] End visit with valid ending odometer
- [ ] Verify segment summary calculations
- [ ] Verify variance calculation (within and exceeding tolerance)
- [ ] Verify reimbursement breakdown
- [ ] Submit to BI and verify success
- [ ] Verify return to dashboard after submission
- [ ] Test app restart during active visit (auto-resume)
- [ ] Test GPS outlier rejection
- [ ] Verify all data persisted correctly

