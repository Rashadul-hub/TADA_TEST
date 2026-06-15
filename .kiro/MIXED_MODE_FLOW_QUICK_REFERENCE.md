# MIXED MODE - QUICK REFERENCE FLOW

## 8-STEP JOURNEY

```
1. DASHBOARD
   ↓ User clicks "Mixed Mode"
   
2. START SCREEN (/mixed-mode-start)
   ├─ Enter starting odometer (required)
   ├─ Optional: Capture odometer photo
   └─ Click "START MIXED MODE"
   ↓
   
3. ACTIVE SCREEN (/mixed-mode-active) ⭐ MAIN SCREEN
   ├─ GPS tracking starts (background)
   ├─ Timer running
   ├─ Map showing route
   ├─ Current mode: PRIVATE (starts here)
   ├─ Can switch modes:
   │  ├─ Click "Public" → Enter odometer → Enter travel cost
   │  └─ Click "Private" → Enter odometer
   ├─ Segment counters update on each switch
   └─ Click "End Mixed Mode"
   ↓
   
4. END SCREEN (/mixed-mode-end)
   ├─ Display: GPS distance, segments, duration
   ├─ Enter ending odometer (required)
   └─ Click "End Mixed Mode"
   ↓
   
5. SEGMENT SUMMARY (/mixed-mode-segment-summary)
   ├─ Display: Odometer details
   ├─ Display: Distance comparison
   ├─ Display: Reimbursement breakdown
   │  ├─ Public: distance × ₹1.0/km
   │  └─ Private: distance × ₹5.0/km
   └─ Click "Proceed to Verification"
   ↓
   
6. VERIFICATION (/mixed-mode-verification)
   ├─ Auto-calculate variance
   ├─ Display: Variance percentage
   ├─ Status: ✓ Approved (≤15%) or ⚠️ Flagged (>15%)
   └─ Click "Proceed to Summary"
   ↓
   
7. FINAL SUMMARY (/mixed-mode-final-summary)
   ├─ Display: Complete visit data
   ├─ Display: Variance status
   ├─ If flagged: Show exception notice
   └─ Click "Submit to BI"
   ↓
   
8. DASHBOARD (/dashboard)
   └─ Visit submitted ✓
```

---

## KEY DATA POINTS

### At Each Screen

| Screen | Input | Output | Calculation |
|--------|-------|--------|-------------|
| Start | Odometer | - | - |
| Active | Mode switches | Segment counts | Increments on switch |
| End | End odometer | - | - |
| Summary | - | Reimbursement | distance × rate/km |
| Verification | - | Variance | ((odo-gps)/odo)×100 |
| Final | - | Status | ≤15% = approved |
| BI | - | Submitted | API call |

---

## MODE SWITCHING LOGIC

```
PRIVATE (Start)
    ↓ Click "Public"
    ├─ Dialog: Enter current odometer
    ├─ Increment: _privateSegments++
    ├─ Switch: _currentMode = 'public'
    ├─ Dialog: Enter travel cost
    └─ Success notification
    
PUBLIC
    ↓ Click "Private"
    ├─ Dialog: Enter current odometer
    ├─ Increment: _publicSegments++
    ├─ Switch: _currentMode = 'private'
    └─ Success notification
    
PRIVATE
    ↓ (repeat as needed)
```

---

## SEGMENT COUNTING EXAMPLE

```
Start: PRIVATE mode
├─ _privateSegments = 0
├─ _publicSegments = 0

User switches to PUBLIC:
├─ Increment CURRENT (private): _privateSegments = 1
├─ Switch mode: _currentMode = 'public'

User switches to PRIVATE:
├─ Increment CURRENT (public): _publicSegments = 1
├─ Switch mode: _currentMode = 'private'

User switches to PUBLIC again:
├─ Increment CURRENT (private): _privateSegments = 2
├─ Switch mode: _currentMode = 'public'

End result:
├─ _privateSegments = 2
├─ _publicSegments = 1
└─ Total segments = 3
```

---

## REIMBURSEMENT CALCULATION EXAMPLE

```
Given:
├─ Total GPS distance: 50 km
├─ Public segments: 1
├─ Private segments: 2
└─ Total segments: 3

Calculation:
├─ Public distance = 50 × (1/3) = 16.67 km
├─ Public reimbursement = 16.67 × ₹1.0 = ₹16.67
├─ Private distance = 50 × (2/3) = 33.33 km
├─ Private reimbursement = 33.33 × ₹5.0 = ₹166.67
└─ Total reimbursement = ₹16.67 + ₹166.67 = ₹183.34
```

---

## VARIANCE CALCULATION EXAMPLE

```
Given:
├─ Start odometer: 1000 km
├─ End odometer: 1050 km
├─ GPS distance: 48 km

Calculation:
├─ Odometer distance = 1050 - 1000 = 50 km
├─ Variance = ((50 - 48) / 50) × 100 = 4%
├─ Status: ✓ Approved (4% ≤ 15%)

Alternative (exceeds tolerance):
├─ GPS distance: 40 km
├─ Variance = ((50 - 40) / 50) × 100 = 20%
└─ Status: ⚠️ Flagged (20% > 15%) → Exception created
```

---

## STATE MANAGEMENT

### AppState Changes
```
Start Screen:
├─ startVisit(VisitType.mixed)
├─ Sets: activeVisitId = UUID
├─ Sets: currentVisitType = MIXED
└─ Sets: visitStatus = ACTIVE

Final Summary:
├─ submitVisitToBI()
├─ endVisit()
├─ Sets: activeVisitId = null
├─ Sets: currentVisit = null
└─ Sets: visitStatus = COMPLETED
```

### GPS Tracking
```
Active Screen:
├─ visitRouteTrackerProvider.startSession()
├─ Background service starts
├─ Listener receives location updates
├─ Points added to state.points
├─ totalKm calculated continuously

End Screen:
├─ visitRouteTrackerProvider.stopSession(clearSession: false)
├─ Remaining points flushed to storage
└─ Service stops (session preserved for auto-resume)
```

---

## VALIDATION RULES

### Odometer Input
- ✓ Required
- ✓ Must be number
- ✓ Must be > 0
- ✓ Must be < 999999
- ✓ Must be > previous reading

### Travel Cost (Public Mode)
- ✓ Required when switching to PUBLIC
- ✓ Must be number
- ✓ Must be >= 0

### Variance
- ✓ Calculated automatically
- ✓ Tolerance: ±15%
- ✓ If exceeds: Exception created

---

## ERROR SCENARIOS

| Scenario | Handling |
|----------|----------|
| Invalid odometer | Show error, stay on screen |
| GPS not available | Show error in error widget |
| Network error on submit | Show error, allow retry |
| App crash during visit | Auto-resume on restart |
| Variance exceeds tolerance | Flag for exception, allow submit |

---

## BACKGROUND PROCESSES

### GPS Collection
- Runs continuously in background service
- Updates every 5-10 seconds
- Filters outliers (unrealistic speed, GPS drift)
- Batch writes every 5 points
- Persisted to Hive for crash recovery

### State Synchronization
- Riverpod watches for changes
- UI rebuilds on state updates
- Map updates in real-time
- Distance recalculated on each point

---

## SUBMISSION FLOW

```
User clicks "Submit to BI"
    ↓
Build visit payload
    ├─ All visit data
    ├─ Officer ID
    ├─ Device ID
    └─ Timestamp
    ↓
Call BISubmissionService.submitVisitToBI()
    ├─ POST to backend API
    ├─ If variance flagged: Create exception
    └─ Return: {success, message, hasExceptions, exceptionCount}
    ↓
If success:
    ├─ Clear GPS tracking
    ├─ End visit in app state
    ├─ Show success notification
    ├─ Wait 1000ms for state propagation
    └─ Navigate to /dashboard
    ↓
If failure:
    ├─ Show error notification
    ├─ Allow retry
    └─ Stay on screen
```

---

## CURRENT STATUS

✅ **Fully Working**:
- Mode switching with correct segment counting
- Odometer validation
- GPS data collection
- Variance calculation (correct formula)
- Reimbursement calculation
- Navigation flow
- State management
- Background GPS tracking

⚠️ **Needs Backend**:
- Mode switch validation (last reading comparison)
- Travel cost validation (backend rules)
- Exception creation and tracking
- Detailed segment persistence
- BI API integration

---

## QUICK TROUBLESHOOTING

| Issue | Check |
|-------|-------|
| Mode switch not working | Verify odometer > start odometer |
| GPS distance not updating | Check location permissions |
| Variance calculation wrong | Verify formula: ((odo-gps)/odo)×100 |
| Segment count wrong | Check increment logic (increment CURRENT mode) |
| Submit fails | Check network, verify BI API endpoint |
| App crashes on restart | Check auto-resume logic in app state |

