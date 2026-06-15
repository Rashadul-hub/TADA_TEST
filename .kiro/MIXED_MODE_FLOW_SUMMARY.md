# Mixed Mode Complete Flow Summary

## Overview
This document provides a complete overview of the mixed mode flow from start to BI submission, including all screens, data flow, and calculations.

---

## Complete Mixed Mode User Flow

```
┌─────────────────────────────────────────────────────────────────┐
│ DASHBOARD                                                       │
│ User clicks "Visit Mode Selection"                              │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ VISIT MODE SELECTION SCREEN                                     │
│ User selects "Mixed Mode"                                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ MIXED MODE START SCREEN (/mixed-mode-start)                     │
│ ─────────────────────────────────────────────────────────────── │
│ • Enter Starting Odometer Reading (required)                    │
│ • Capture Odometer Photo (optional)                             │
│ • Click "START MIXED MODE"                                      │
│                                                                 │
│ Data Collected:                                                 │
│ • startOdometer: double                                         │
│ • startTime: DateTime.now()                                     │
│ • odometerImagePath: string (optional)                          │
│                                                                 │
│ State Updates:                                                  │
│ • currentVisitType = VisitType.mixed                            │
│ • activeVisitId = UUID generated                               │
│ • visitStatus = VisitStatus.active                              │
│ • Persisted to SharedPreferences                                │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ MIXED MODE ACTIVE SCREEN (/mixed-mode-active)                   │
│ ─────────────────────────────────────────────────────────────── │
│ Parameters Received:                                            │
│ • startOdometer: double                                         │
│ • startTime: DateTime                                           │
│                                                                 │
│ Screen Components:                                              │
│ • Timer (increments every second)                               │
│ • Map (shows GPS tracking in real-time)                         │
│ • GPS Distance Card (updates as you move)                       │
│ • Mode Indicator (shows PRIVATE or PUBLIC)                      │
│ • Segment Counters (Public: 0, Private: 0)                      │
│ • Mode Switch Buttons (Public, Private)                         │
│ • End Button                                                    │
│                                                                 │
│ Background Processes:                                           │
│ • GPS tracking via VisitRouteTrackerProvider                    │
│ • Location points collected every 5-10 seconds                  │
│ • Kalman filtering applied to GPS data                          │
│ • Outlier detection enabled                                     │
│ • Batch persistence to local database                           │
│                                                                 │
│ Initial State:                                                  │
│ • currentMode = "private" (mixed mode ALWAYS starts in PRIVATE) │
│ • publicSegments = 0                                            │
│ • privateSegments = 0                                           │
│                                                                 │
│ User Actions:                                                   │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ ACTION 1: Switch to PUBLIC Mode                             │ │
│ │ ─────────────────────────────────────────────────────────── │ │
│ │ User clicks "Public" button                                 │ │
│ │                                                             │ │
│ │ Dialog appears with 3 fields:                               │ │
│ │ 1. Last Odometer Number (km)                                │ │
│ │    • Validation: > startOdometer                            │ │
│ │    • Example: 4525.5                                        │ │
│ │                                                             │ │
│ │ 2. Current Location Name                                    │ │
│ │    • Validation: not empty, found in backend                │ │
│ │    • Auto-fetches coordinates from backend                  │ │
│ │    • Example: "Downtown Market"                             │ │
│ │    • Coordinates: 28.6139, 77.2090                          │ │
│ │                                                             │ │
│ │ 3. Destination Location Name                                │ │
│ │    • Validation: not empty, found in backend                │ │
│ │    • Auto-fetches coordinates from backend                  │ │
│ │    • Example: "Airport Terminal"                            │ │
│ │    • Coordinates: 28.5721, 77.1884                          │ │
│ │                                                             │ │
│ │ On Success:                                                 │ │
│ │ • privateSegments++ (increment CURRENT mode before switch)  │ │
│ │ • currentMode = "public"                                    │ │
│ │ • Dialog closes                                             │ │
│ │ • Success notification shows location names                 │ │
│ │                                                             │ │
│ │ Data Collected:                                             │ │
│ │ • lastOdometer: double                                      │ │
│ │ • currentLocationName: string                               │ │
│ │ • currentLocationLat: string                                │ │
│ │ • currentLocationLng: string                                │ │
│ │ • destinationLocationName: string                           │ │
│ │ • destinationLocationLat: string                            │ │
│ │ • destinationLocationLng: string                            │ │
│ └─────────────────────────────────────────────────────────────┘ │
│                                                                 │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ ACTION 2: Switch Back to PRIVATE Mode                       │ │
│ │ ─────────────────────────────────────────────────────────── │ │
│ │ User clicks "Private" button                                │ │
│ │                                                             │ │
│ │ No dialog appears (immediate switch)                        │ │
│ │                                                             │ │
│ │ On Success:                                                 │ │
│ │ • publicSegments++ (increment CURRENT mode before switch)   │ │
│ │ • currentMode = "private"                                   │ │
│ │ • Success notification shows "Switched to PRIVATE mode"     │ │
│ └─────────────────────────────────────────────────────────────┘ │
│                                                                 │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ ACTION 3: End Mixed Mode Visit                              │ │
│ │ ─────────────────────────────────────────────────────────── │ │
│ │ User clicks "End Mixed Mode" button                         │ │
│ │                                                             │ │
│ │ Data Collected:                                             │ │
│ │ • totalDistance: route.totalKm (from GPS tracking)          │ │
│ │ • publicSegments: counter                                   │ │
│ │ • privateSegments: counter                                  │ │
│ │ • duration: _stopwatch.elapsedMilliseconds / 1000           │ │
│ │                                                             │ │
│ │ Navigates to: /mixed-mode-end                               │ │
│ └─────────────────────────────────────────────────────────────┘ │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ MIXED MODE END SCREEN (/mixed-mode-end)                         │
│ ─────────────────────────────────────────────────────────────── │
│ Parameters Received:                                            │
│ • startOdometer: double                                         │
│ • startTime: DateTime                                           │
│ • totalDistance: double (GPS distance)                          │
│ • publicSegments: int                                           │
│ • privateSegments: int                                          │
│ • duration: int (seconds)                                       │
│                                                                 │
│ Screen Components:                                              │
│ • Summary Card showing:                                         │
│   - GPS Distance                                                │
│   - Public Segments                                             │
│   - Private Segments                                            │
│   - Duration                                                    │
│ • Ending Odometer Input (required)                              │
│ • End Button                                                    │
│                                                                 │
│ User Action:                                                    │
│ • Enter Ending Odometer Reading                                 │
│ • Validation: > startOdometer                                   │
│ • Click "End Mixed Mode"                                        │
│                                                                 │
│ Data Calculated:                                                │
│ • odometerDistance = endOdometer - startOdometer                │
│                                                                 │
│ Navigates to: /mixed-mode-segment-summary                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ MIXED MODE SEGMENT SUMMARY SCREEN (/mixed-mode-segment-summary) │
│ ─────────────────────────────────────────────────────────────── │
│ Parameters Received:                                            │
│ • startOdometer: double                                         │
│ • endOdometer: double                                           │
│ • totalDistance: double (GPS distance)                          │
│ • publicSegments: int                                           │
│ • privateSegments: int                                          │
│ • duration: int (seconds)                                       │
│                                                                 │
│ Data Calculated:                                                │
│ • odometerDistance = endOdometer - startOdometer                │
│                                                                 │
│ Reimbursement Calculation:                                      │
│ • Public Rate: ₹1.0 per km                                      │
│ • Private Rate: ₹5.0 per km                                     │
│                                                                 │
│ Example (2 segments, 2.45 km total):                            │
│ • Average per segment: 2.45 / 2 = 1.225 km                      │
│ • Public: 1.225 km × ₹1.0 = ₹1.225                              │
│ • Private: 1.225 km × ₹5.0 = ₹6.125                             │
│ • Total: ₹7.35                                                  │
│                                                                 │
│ Screen Components:                                              │
│ • Segment breakdown showing:                                    │
│   - Public segments count and distance                          │
│   - Private segments count and distance                         │
│   - Reimbursement for each segment type                         │
│   - Total reimbursement                                         │
│ • Proceed Button                                                │
│                                                                 │
│ Navigates to: /mixed-mode-verification                          │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ MIXED MODE VERIFICATION SCREEN (/mixed-mode-verification)       │
│ ─────────────────────────────────────────────────────────────── │
│ Parameters Received:                                            │
│ • startOdometer: double                                         │
│ • endOdometer: double                                           │
│ • totalDistance: double (GPS distance)                          │
│ • publicSegments: int                                           │
│ • privateSegments: int                                          │
│ • duration: int (seconds)                                       │
│                                                                 │
│ Data Calculated:                                                │
│ • odometerDistance = endOdometer - startOdometer                │
│ • variance = ((odometerDistance - totalDistance) / odometerDistance) * 100 │
│ • isWithinTolerance = variance.abs() <= 15                      │
│                                                                 │
│ Variance Calculation Examples:                                  │
│ • Perfect match (2.45 km odometer, 2.45 km GPS):               │
│   variance = ((2.45 - 2.45) / 2.45) * 100 = 0%                 │
│   Status: "Within Tolerance"                                    │
│                                                                 │
│ • GPS less (2.45 km odometer, 2.30 km GPS):                    │
│   variance = ((2.45 - 2.30) / 2.45) * 100 = 6.12%              │
│   Status: "Within Tolerance"                                    │
│                                                                 │
│ • GPS more (2.45 km odometer, 2.60 km GPS):                    │
│   variance = ((2.45 - 2.60) / 2.45) * 100 = -6.12%             │
│   Status: "Within Tolerance"                                    │
│                                                                 │
│ • Exceeds tolerance (2.45 km odometer, 2.00 km GPS):           │
│   variance = ((2.45 - 2.00) / 2.45) * 100 = 18.37%             │
│   Status: "Exceeds Tolerance - Exception Flagged"               │
│                                                                 │
│ Screen Components:                                              │
│ • Verification details showing:                                 │
│   - Odometer distance                                           │
│   - GPS distance                                                │
│   - Variance percentage                                         │
│   - Tolerance status                                            │
│   - Exception flag (if applicable)                              │
│ • Proceed Button                                                │
│                                                                 │
│ Navigates to: /mixed-mode-final-summary                         │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ MIXED MODE FINAL SUMMARY SCREEN (/mixed-mode-final-summary)     │
│ ─────────────────────────────────────────────────────────────── │
│ Parameters Received:                                            │
│ • startOdometer: double                                         │
│ • endOdometer: double                                           │
│ • totalDistance: double (GPS distance)                          │
│ • publicSegments: int                                           │
│ • privateSegments: int                                          │
│ • duration: int (seconds)                                       │
│ • variance: double                                              │
│ • verificationStatus: string                                    │
│                                                                 │
│ Screen Components:                                              │
│ • Complete visit summary showing:                               │
│   - Start and end odometer readings                             │
│   - Odometer distance                                           │
│   - GPS distance                                                │
│   - Public and private segment counts                           │
│   - Duration                                                    │
│   - Variance percentage                                         │
│   - Verification status                                         │
│   - Reimbursement breakdown                                     │
│   - Total reimbursement amount                                  │
│ • Submit to BI Button                                           │
│                                                                 │
│ User Action:                                                    │
│ • Review all data                                               │
│ • Click "Submit to BI"                                          │
│                                                                 │
│ On Submit:                                                      │
│ • Data is sent to BI system via BISubmissionService             │
│ • Visit is marked as completed                                  │
│ • activeVisitId is cleared                                      │
│ • Navigates to: /dashboard                                      │
│ • Submission confirmation is shown                              │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ DASHBOARD                                                       │
│ Visit is complete and submitted                                 │
│ User can start a new visit or view analytics                    │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow Summary

### Data Collected at Each Stage:

**Start Screen:**
- startOdometer (double)
- startTime (DateTime)
- odometerImagePath (string, optional)

**Active Screen:**
- GPS location points (List<LocationData>)
- totalDistance (double, calculated from GPS)
- publicSegments (int, counter)
- privateSegments (int, counter)
- duration (int, from stopwatch)
- Mode switch data (location names, coordinates)

**End Screen:**
- endOdometer (double)

**Segment Summary:**
- odometerDistance (calculated)
- Reimbursement breakdown (calculated)

**Verification Screen:**
- variance (calculated)
- verificationStatus (calculated)

**Final Summary:**
- All above data consolidated
- Ready for BI submission

---

## State Management

### AppStateProvider:
- `currentVisitType`: VisitType.mixed
- `activeVisitId`: UUID
- `visitStatus`: VisitStatus.active
- `currentVisit`: Visit object

### VisitRouteTrackerProvider:
- `points`: List<LocationData>
- `totalKm`: double
- Session management

### LocationTrackingProvider:
- `averageSpeed`: double
- `currentAddress`: string
- `totalDistance`: double

---

## Calculations

### Variance Formula:
```
variance = ((odometerDistance - gpsDistance) / odometerDistance) * 100
```

### Tolerance Check:
```
isWithinTolerance = variance.abs() <= 15
```

### Reimbursement:
```
publicReimbursement = publicDistance * 1.0
privateReimbursement = privateDistance * 5.0
totalReimbursement = publicReimbursement + privateReimbursement
```

---

## Key Features

✅ Mixed mode starts in PRIVATE mode
✅ GPS tracking throughout entire visit
✅ Mode switching with 3-field form for PUBLIC mode
✅ Segment counting (increments CURRENT mode before switching)
✅ Variance calculation with tolerance checking
✅ Reimbursement breakdown by segment type
✅ Auto-resume on app restart
✅ BI submission with complete data
✅ Comprehensive logging for debugging
✅ Input validation at each step

---

## Testing Checklist

- [ ] Start mixed mode with valid odometer
- [ ] Verify app navigates to active screen
- [ ] Verify timer starts and increments
- [ ] Verify map shows GPS tracking
- [ ] Verify mode indicator shows PRIVATE
- [ ] Switch to PUBLIC mode with 3-field form
- [ ] Verify private segment counter increments
- [ ] Verify mode switches to PUBLIC
- [ ] Switch back to PRIVATE mode
- [ ] Verify public segment counter increments
- [ ] End visit and enter end odometer
- [ ] Verify segment summary shows correct reimbursement
- [ ] Verify variance calculation is correct
- [ ] Verify final summary shows all data
- [ ] Submit to BI and verify completion
- [ ] Test auto-resume by backgrounding app
- [ ] Test validation with invalid inputs

---

## Conclusion

The mixed mode flow is complete and ready for testing. All screens are properly configured, all data is collected and calculated correctly, and all routes are properly protected. The app should now provide a seamless mixed mode experience with proper state management, GPS tracking, mode switching, and BI submission.
