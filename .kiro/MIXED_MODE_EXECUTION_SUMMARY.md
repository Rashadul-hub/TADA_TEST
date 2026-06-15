# MIXED MODE - CODE EXECUTION FLOW SUMMARY

## COMPLETE EXECUTION PATH

### STEP 1: START SCREEN EXECUTION
**File**: `lib/screens/mixed_visits/mixed_mode_start_screen.dart`

```
_handleStart() {
  1. Validate odometer input
     - Check not empty
     - Check valid number
     - Check > 0 and < 999999
     - If photo captured: Check matches OCR (±0.01)
  
  2. Parse odometer value
     - double odometer = double.parse(_odometerController.text)
     - DateTime startTime = DateTime.now()
  
  3. Start visit in app state
     - ref.read(appStateProvider.notifier).startVisit(VisitType.mixed)
     - This generates UUID for activeVisitId
     - Sets currentVisitType = MIXED
     - Sets visitStatus = ACTIVE
     - Persists to SharedPreferences
  
  4. Wait for state propagation
     - await Future.delayed(Duration(milliseconds: 500))
  
  5. Navigate to active screen
     - context.go('/mixed-mode-active', extra: {
         'startOdometer': odometer,
         'startTime': startTime,
       })
}
```

---

### STEP 2: ACTIVE SCREEN INITIALIZATION
**File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

```
initState() {
  1. Initialize local variables
     - _startTime = widget.startTime
     - _stopwatch = Stopwatch()..start()
     - _currentMode = 'private'  // ALWAYS starts PRIVATE
     - _publicSegments = 0
     - _privateSegments = 0
  
  2. In postFrameCallback:
     - final appState = ref.read(appStateProvider)
     - Print app state for debugging
     
     - ref.read(visitRouteTrackerProvider.notifier).startSession(
         visitId: appState.activeVisitId,
         visitType: appState.currentVisitType,
       )
     
     This calls:
     a) Check if NEW or RESUMED session
     b) If NEW:
        - Clear state.points
        - Reset Kalman filter
        - Clear Hive storage
     c) If RESUMED:
        - Load GPS points from Hive
        - Restore state.points
     d) Request location permissions
     e) Save session to SharedPreferences
     f) Setup background service listener
     g) Start background service
}

build() {
  1. Watch providers
     - final route = ref.watch(visitRouteTrackerProvider)
     - final locationTracking = ref.watch(locationTrackingProvider)
  
  2. Display UI
     - Timer (from _stopwatch)
     - Map (from route.points)
     - Distance card (from route.totalKm)
     - Stats card (from locationTracking)
     - Mode indicator (from _currentMode)
     - Segment counters (from _publicSegments, _privateSegments)
     - Mode switch buttons
     - End button
}
```

---

### STEP 3: GPS DATA COLLECTION (BACKGROUND)
**File**: `lib/providers/visit_route_tracker_provider.dart`

```
_setupBackgroundServiceListener() {
  FlutterBackgroundService().on('update').listen((event) async {
    1. Parse location from event
       - latitude, longitude, timestamp, accuracy, altitude, speed, heading
    
    2. Check for duplicates
       - if (state.points.isEmpty || state.points.last.timestamp != newLoc.timestamp)
       - Skip if exact duplicate (< 1m)
    
    3. Outlier detection
       a) Check unrealistic speed
          - if (distanceDiff > 200m && timeDiffSeconds < 2) → REJECT
       
       b) Check GPS drift
          - if (headingDiff > 90° && distanceDiff < 50m) → REJECT
    
    4. Add to state
       - var updatedPoints = [...state.points, newLoc]
       - if (updatedPoints.length > 500) → Prune oldest
       - state = VisitRouteState(points: updatedPoints)
    
    5. Batch write to storage
       - if (updatedPoints.length % 5 == 0)
       - await LocalDatabaseService.saveLocationBatch(batch)
    
    6. Update totalKm
       - state.totalKm = LocationService.calculateTotalDistance(points)
  })
}
```

---

### STEP 4: MODE SWITCHING
**File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

```
_switchMode(String newMode) {
  if (_currentMode == newMode) return;  // Already in this mode
  
  _showModeSwitchDialog(newMode) {
    1. Show dialog asking for "Current Odometer Reading"
    
    2. On submit:
       a) Validate odometer
          - Check not empty
          - Check valid number
          - Check > start odometer
       
       b) Increment CURRENT mode's segment counter
          - if (_currentMode == 'public') {
              _publicSegments++
            } else {
              _privateSegments++
            }
       
       c) Switch to new mode
          - _currentMode = newMode
       
       d) Show success notification
       
       e) If switching to PUBLIC:
          - _showPublicModeDialog(currentOdometer)
          - Ask for travel cost
          - Validate travel cost >= 0
          - Show success notification
  }
}
```

---

### STEP 5: END VISIT
**File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

```
_handleEnd() {
  1. Read current state
     - final route = ref.read(visitRouteTrackerProvider)
     - final locationTracking = ref.read(locationTrackingProvider)
     - final duration = Duration(seconds: _stopwatch.elapsed.inSeconds)
  
  2. Print comprehensive logging
     - Duration, distance, points, speed, address, segments
  
  3. Stop tracking
     - ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: false)
     - This flushes remaining points to storage
  
  4. Navigate to end screen
     - context.push('/mixed-mode-end', extra: {
         'startOdometer': widget.startOdometer,
         'startTime': _startTime,
         'totalDistance': route.totalKm,
         'publicSegments': _publicSegments,
         'privateSegments': _privateSegments,
         'duration': _stopwatch.elapsedMilliseconds ~/ 1000,
       })
}
```

---

### STEP 6: END SCREEN
**File**: `lib/screens/mixed_visits/mixed_mode_end_screen.dart`

```
_handleEnd() {
  1. Validate ending odometer
     - Check not empty
     - Check valid number
     - Check >= start odometer
  
  2. Calculate odometer distance
     - odometerDistance = endOdometer - startOdometer
  
  3. Navigate to segment summary
     - context.push('/mixed-mode-segment-summary', extra: {
         'startOdometer': widget.startOdometer,
         'endOdometer': endOdometer,
         'totalDistance': widget.totalDistance,
         'publicSegments': widget.publicSegments,
         'privateSegments': widget.privateSegments,
         'duration': widget.duration,
       })
}
```

---

### STEP 7: SEGMENT SUMMARY
**File**: `lib/screens/mixed_visits/mixed_mode_segment_summary_screen.dart`

```
build() {
  1. Calculate odometer distance
     - odometerDistance = endOdometer - startOdometer
  
  2. Display odometer details
     - Starting Odometer
     - Ending Odometer
     - Odometer Distance
  
  3. Display distance comparison
     - GPS Distance
     - Odometer Distance
  
  4. Display segment breakdown
     - Public Segments count
     - Private Segments count
  
  5. Calculate and display reimbursement
     - totalSegments = publicSegments + privateSegments
     - publicDistance = totalDistance × (publicSegments / totalSegments)
     - publicReimbursement = publicDistance × 1.0
     - privateDistance = totalDistance × (privateSegments / totalSegments)
     - privateReimbursement = privateDistance × 5.0
     - totalReimbursement = publicReimbursement + privateReimbursement
  
  6. Display duration
}

_handleProceed() {
  1. Navigate to verification
     - context.push('/mixed-mode-verification', extra: {...})
}
```

---

### STEP 8: VERIFICATION
**File**: `lib/screens/mixed_visits/mixed_mode_verification_screen.dart`

```
initState() {
  _performVerification() {
    1. Calculate odometer distance
       - odometerDistance = endOdometer - startOdometer
    
    2. Calculate variance (CORRECT FORMULA)
       - variance = ((odometerDistance - gpsDistance) / odometerDistance) × 100
    
    3. Check tolerance
       - isWithinTolerance = variance.abs() <= 15
    
    4. Set status
       - verificationStatus = isWithinTolerance ? 'approved' : 'flagged'
    
    5. Show notification
       - If approved: showSuccess('Verification passed')
       - If flagged: showWarning('Variance detected: X%')
  }
}

build() {
  1. Display verification results
     - Odometer Distance
     - GPS Distance
     - Variance percentage (with color)
     - Status box (approved/flagged)
     - Segment counts
}

_handleProceed() {
  1. Navigate to final summary
     - context.push('/mixed-mode-final-summary', extra: {
         ...,
         'variance': _variance,
         'verificationStatus': _verificationStatus,
       })
}
```

---

### STEP 9: FINAL SUMMARY
**File**: `lib/screens/mixed_visits/mixed_mode_final_summary_screen.dart`

```
build() {
  1. Display complete visit summary
     - Mode: "Mixed / Multi-segment"
     - Odometer Distance
     - GPS Distance
     - Variance percentage
     - Duration
     - Public Segments
     - Private Segments
     - If flagged: Exception notice
}

_handleSubmit() {
  1. Get current visit from app state
     - final appState = ref.read(appStateProvider)
     - var currentVisit = appState.currentVisit
     - final user = appState.user
  
  2. Update visit if needed
     - if (currentVisit.endTime == null) {
         currentVisit = currentVisit.copyWith(
           endTime: DateTime.now(),
           status: VisitStatus.completed,
           totalGpsDistance: widget.totalDistance,
         )
       }
  
  3. Submit to BI
     - final result = await BISubmissionService.submitVisitToBI(
         visit: currentVisit,
         officerId: user.id,
         deviceId: appState.deviceId,
       )
  
  4. If success:
     a) Clear GPS tracking
        - ref.read(visitRouteTrackerProvider.notifier).clear()
     
     b) End visit in app state
        - ref.read(appStateProvider.notifier).endVisit(
            null,
            totalGpsKm: widget.totalDistance,
          )
        - This sets:
          - activeVisitId = null
          - currentVisit = null
          - currentVisitType = null
          - visitStatus = COMPLETED
          - Clears SharedPreferences
     
     c) Show success notification
        - If no exceptions: "Visit submitted successfully"
        - If exceptions: "Visit submitted with X exception(s)"
     
     d) Wait for state propagation
        - await Future.delayed(Duration(milliseconds: 1000))
     
     e) Navigate to dashboard
        - context.go('/dashboard')
  
  5. If failure:
     - Show error notification
     - Allow retry
}
```

---

### STEP 10: ROUTER REDIRECT
**File**: `lib/config/routes.dart`

```
routerProvider redirect() {
  1. Check app initialization
     - if (!appInitialized) return null  // Wait
  
  2. Check authentication
     - if (!isLoggedIn && !isPublic) return '/'
  
  3. Check active visit
     - if (isLoggedIn && activeVisitId != null && loc == '/dashboard')
     - Allow (don't redirect) - submission flow needs this
  
  4. Route to dashboard
     - if (isLoggedIn && loc == '/') return '/dashboard'
  
  5. Allow navigation
     - return null
}
```

---

### STEP 11: DASHBOARD
**File**: `lib/screens/dashboard/dashboard_screen.dart`

```
build() {
  1. Display dashboard
     - activeVisitId is now null
     - User can start new visit
     - Can view analytics
     - Can view submission history
}
```

---

## KEY STATE TRANSITIONS

```
AppState:
  activeVisitId: null → UUID (on start) → null (on submit)
  currentVisitType: null → MIXED (on start) → null (on submit)
  visitStatus: COMPLETED → ACTIVE (on start) → COMPLETED (on submit)

VisitRouteTracker:
  points: [] → [GPS points...] (during visit) → [] (on clear)
  totalKm: 0 → calculated (during visit) → 0 (on clear)

Local Variables (Active Screen):
  _currentMode: 'private' → 'public' (on switch) → 'private' (on switch)
  _publicSegments: 0 → 1 (on switch to public) → 1 (stays)
  _privateSegments: 0 → 1 (on switch to private) → 1 (stays)
```

---

## CRITICAL POINTS

1. **Mode Initialization**: Always starts in PRIVATE mode
2. **Segment Counting**: Increment CURRENT mode before switching
3. **Variance Formula**: ((odometer - gps) / odometer) × 100
4. **State Propagation**: Wait 500ms after state changes before navigation
5. **GPS Persistence**: Batch write every 5 points to prevent data loss
6. **Session Cleanup**: Clear activeVisitId BEFORE navigating to dashboard
7. **Background Service**: Runs continuously until explicitly stopped

---

## TESTING EXECUTION PATH

```
1. Start mixed mode
   - Verify activeVisitId is set
   - Verify GPS tracking starts
   - Verify _currentMode = 'private'

2. Switch to public
   - Verify _privateSegments = 1
   - Verify _currentMode = 'public'
   - Verify travel cost dialog appears

3. Switch to private
   - Verify _publicSegments = 1
   - Verify _currentMode = 'private'

4. End visit
   - Verify GPS tracking stops
   - Verify data passed to end screen

5. Submit to BI
   - Verify activeVisitId = null
   - Verify navigation to dashboard
   - Verify success notification
```

